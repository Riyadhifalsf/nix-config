#!/usr/bin/env python3
import ctypes
import fcntl
import os
import re
import signal
import subprocess
import time
from pathlib import Path

DISPLAY = os.environ.get("DISPLAY")
if not DISPLAY:
    raise SystemExit("X11 DISPLAY is not set")

runtime = Path(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}"))
runtime.mkdir(parents=True, exist_ok=True)
lock_file = open(runtime / "xfce-topbar-toggle.lock", "w")
try:
    fcntl.flock(lock_file.fileno(), fcntl.LOCK_EX | fcntl.LOCK_NB)
except BlockingIOError:
    raise SystemExit(0)

x11 = ctypes.CDLL("libX11.so.6")
x11.XOpenDisplay.argtypes = [ctypes.c_char_p]
x11.XOpenDisplay.restype = ctypes.c_void_p
x11.XDefaultRootWindow.argtypes = [ctypes.c_void_p]
x11.XDefaultRootWindow.restype = ctypes.c_ulong
x11.XDefaultScreen.argtypes = [ctypes.c_void_p]
x11.XDefaultScreen.restype = ctypes.c_int
x11.XDisplayWidth.argtypes = [ctypes.c_void_p, ctypes.c_int]
x11.XDisplayWidth.restype = ctypes.c_int
x11.XKeysymToKeycode.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
x11.XKeysymToKeycode.restype = ctypes.c_ubyte
x11.XQueryPointer.argtypes = [
    ctypes.c_void_p, ctypes.c_ulong,
    ctypes.POINTER(ctypes.c_ulong), ctypes.POINTER(ctypes.c_ulong),
    ctypes.POINTER(ctypes.c_int), ctypes.POINTER(ctypes.c_int),
    ctypes.POINTER(ctypes.c_int), ctypes.POINTER(ctypes.c_int),
    ctypes.POINTER(ctypes.c_uint),
]
x11.XQueryPointer.restype = ctypes.c_int
x11.XFlush.argtypes = [ctypes.c_void_p]
x11.XSync.argtypes = [ctypes.c_void_p, ctypes.c_int]
x11.XUnmapWindow.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
x11.XUnmapWindow.restype = ctypes.c_int

xdpy = x11.XOpenDisplay(None)
if not xdpy:
    raise SystemExit("Could not open X11 display")
root = x11.XDefaultRootWindow(xdpy)
screen_width = x11.XDisplayWidth(xdpy, x11.XDefaultScreen(xdpy))
xwininfo = os.environ.get("XWININFO", "xwininfo")
button_mask = (1 << 8) | (1 << 9) | (1 << 10) | (1 << 11) | (1 << 12)
was_pressed = False
last_click = None



def close_quick_center():
    """Close the running Quick Center and suppress the second launcher activation."""
    runtime = Path(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}"))
    pidfile = runtime / "quick-center.pid"
    last_toggle = runtime / "quick-center-last-toggle-ms"

    # The launcher writes this before the second panel activation can reopen it.
    try:
        last_toggle.write_text(str(int(time.time() * 1000)))
    except OSError:
        pass

    candidates = []
    try:
        candidates.append(int(pidfile.read_text().strip()))
    except (OSError, ValueError):
        pass

    # Avoid a subprocess/pgrep race: locate the GTK process directly in /proc.
    try:
        for entry in os.scandir("/proc"):
            if not entry.name.isdigit():
                continue
            pid = int(entry.name)
            if pid == os.getpid() or pid in candidates:
                continue
            try:
                cmdline = Path(entry.path, "cmdline").read_bytes()
            except OSError:
                continue
            argv = [part.decode(errors="ignore") for part in cmdline.split(b"\0") if part]
            if any(
                Path(arg).name.endswith("-quick-center.py") or Path(arg).name == "quick-center.py"
                for arg in argv[1:]
            ):
                candidates.append(pid)
    except OSError:
        pass

    for pid in dict.fromkeys(candidates):
        if pid == os.getpid():
            continue
        try:
            argv = [part.decode(errors="ignore") for part in Path(f"/proc/{pid}/cmdline").read_bytes().split(b"\0") if part]
            # Only target the Python process whose script argument is the
            # Nix-store Quick Center entry point; never a shell that mentions it.
            is_quick_center = any(
                Path(arg).name.endswith("-quick-center.py") or Path(arg).name == "quick-center.py"
                for arg in argv[1:]
            )
            if not is_quick_center:
                continue
            os.kill(pid, signal.SIGUSR1)
            return True
        except (OSError, ProcessLookupError):
            continue
    return False

def unmap_quick_center_window():
    """Hide the Quick Center window immediately on its launcher double-click."""
    try:
        output = subprocess.check_output(
            [xwininfo, "-root", "-tree"],
            text=True, stderr=subprocess.DEVNULL, timeout=0.5,
        )
    except (OSError, subprocess.SubprocessError):
        return False

    pattern = re.compile(
        r'^\s{5}(0x[0-9a-fA-F]+) "([^"]*)": \("([^"]*)" "([^"]*)"\)\s+'
    )
    for line in output.splitlines():
        match = pattern.match(line)
        if not match:
            continue
        wid, title, instance, wm_class = match.groups()
        identity = f"{title} {instance} {wm_class}".lower()
        if "quick-center.py" in identity or title.startswith("Babeh"):
            x11.XUnmapWindow(xdpy, int(wid, 16))
            x11.XSync(xdpy, 0)
            return True
    return False

def close_open_topbar_popups():
    """Unmap visible status applet popovers; leave normal app windows untouched."""
    try:
        output = subprocess.check_output(
            [xwininfo, "-root", "-tree"],
            text=True, stderr=subprocess.DEVNULL, timeout=0.25,
        )
    except (OSError, subprocess.SubprocessError):
        return

    pattern = re.compile(
        r'^\s{5}(0x[0-9a-fA-F]+) "([^"]*)": \("([^"]*)" "([^"]*)"\)\s+'
        r'(\d+)x(\d+)([+-]-?\d+)([+-]-?\d+)'
    )
    tokens = (
        "networkmanager", "nm-applet", "blueman", "pulse", "volume",
        "notification", "notify", "battery", "power-manager", "statusnotifier",
        "clock", "calendar", "xfce4-power-manager",
    )
    to_unmap = []
    for line in output.splitlines():
        match = pattern.match(line)
        if not match:
            continue
        wid, title, instance, wm_class, width, height, left, top = match.groups()
        width, height = int(width), int(height)
        left, top = int(left[1:]), int(top[1:])
        if width < 40 or height < 24:
            continue
        identity = f"{title} {instance} {wm_class}".lower()
        known_applet = any(token in identity for token in tokens)
        # XFCE status menus, notifications and GTK tooltips all use wrapper-2.0.
        # Limit this rule to the right-hand status area and the space below the bar,
        # so ordinary application windows and the 32px panel widgets are untouched.
        generic_popup = (
            wm_class.lower() == "wrapper-2.0"
            and left >= int(screen_width * 0.62)
            and -20 <= top <= 700
            and 40 <= width <= 760
            and 24 <= height <= 760
        )
        # Some tray integrations (including XFCE's own status menus) create
        # separate xfce4-panel utility/popup windows instead of wrapper-2.0.
        panel_applet_popup = (
            wm_class.lower() == "xfce4-panel"
            and left >= int(screen_width * 0.62)
            and 32 <= top <= 700
            and 80 <= width <= 760
            and 50 <= height <= 760
        )
        if known_applet or generic_popup or panel_applet_popup:
            to_unmap.append(int(wid, 16))

    for wid in to_unmap:
        x11.XUnmapWindow(xdpy, wid)
    if to_unmap:
        x11.XSync(xdpy, 0)

while True:
    root_ret = ctypes.c_ulong()
    child_ret = ctypes.c_ulong()
    root_x, root_y, win_x, win_y = (ctypes.c_int() for _ in range(4))
    mask = ctypes.c_uint()
    ok = x11.XQueryPointer(
        xdpy, root, ctypes.byref(root_ret), ctypes.byref(child_ret),
        ctypes.byref(root_x), ctypes.byref(root_y),
        ctypes.byref(win_x), ctypes.byref(win_y), ctypes.byref(mask),
    )
    pressed = bool(ok and mask.value & button_mask)
    new_click = pressed and not was_pressed
    was_pressed = pressed

    if new_click:
        x, y = root_x.value, root_y.value
        # Battery, network, Bluetooth, sound, notifications, profile and clock
        # occupy the right-hand status region of this XFCE panel.
        in_status_cluster = x >= int(screen_width * 0.64) and 0 <= y < 40
        if in_status_cluster:
            now = time.monotonic()
            if last_click and now - last_click[0] <= 0.42 and abs(x - last_click[1]) <= 18 and abs(y - last_click[2]) <= 10:
                # Let the applet process the second click, then unmap its
                # visible popup. This also closes Blueman's non-Escape GTK menu.
                time.sleep(0.055)
                # The dedicated Quick Center icon sits immediately left of the clock.
                # Close the panel directly on a double-click instead of letting the
                # launcher's second activation reopen it.
                quick_center_zone = (
                    int(screen_width * 0.895) <= x <= int(screen_width * 0.92)
                )
                if quick_center_zone:
                    # Hide the glass panel synchronously, then destroy its GTK process.
                    unmap_quick_center_window()
                    close_quick_center()
                close_open_topbar_popups()
                last_click = None
            else:
                last_click = (now, x, y)
        else:
            last_click = None

    time.sleep(0.01)
