import ctypes
import os
import re
import signal
import socket
import subprocess
import sys
from pathlib import Path
import pwd
import platform
import gi

gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, Gdk, GLib


CSS = b"""
window.control-center { background-color: rgba(0,0,0,0); }
.panel-shell {
  background-color: rgba(24, 27, 32, 0.88);
  background-image: linear-gradient(145deg, rgba(55,60,68,0.88), rgba(27,30,36,0.92));
  border: 1px solid rgba(255,255,255,0.17);
  border-radius: 25px;
  color: #f5f5f7;
}
.profile-row { padding: 10px 14px 8px 14px; }
button.profile-card, button.power-button, button.tile, button.back-button,
button.choice, button.small-action {
  color: #f5f5f7;
  background-color: rgba(255,255,255,0.075);
  background-image: linear-gradient(145deg, rgba(255,255,255,0.13), rgba(255,255,255,0.035));
  border: 1px solid rgba(255,255,255,0.14);
  box-shadow: inset 0 1px 0 rgba(255,255,255,0.055);
}
button.profile-card {
  border-radius: 0;
  padding: 3px 4px;
  background-color: transparent;
  background-image: none;
  border: 1px solid transparent;
  box-shadow: none;
}
button.profile-card:hover, button.power-button:hover {
  background-color: transparent;
  background-image: none;
  border-color: transparent;
  box-shadow: none;
}
button.tile:hover, button.back-button:hover, button.choice:hover, button.small-action:hover {
  background-color: rgba(225,235,250,0.105);
  background-image: linear-gradient(145deg, rgba(255,255,255,0.19), rgba(210,225,245,0.055));
  border-color: rgba(255,255,255,0.27);
  box-shadow: inset 0 1px 0 rgba(255,255,255,0.13), 0 5px 18px rgba(0,0,0,0.16);
}
button.tile:active, button.back-button:active, button.choice:active, button.small-action:active {
  background-color: rgba(225,235,250,0.16);
  background-image: linear-gradient(145deg, rgba(255,255,255,0.21), rgba(210,225,245,0.085));
  border-color: rgba(255,255,255,0.32);
  box-shadow: inset 0 1px 5px rgba(0,0,0,0.13);
}
button.profile-card:active, button.power-button:active {
  background-color: transparent;
  background-image: none;
  border-color: transparent;
  box-shadow: none;
}
button.tile:active, button.choice.active {
  background-color: rgba(225,235,250,0.16);
  background-image: linear-gradient(145deg, rgba(255,255,255,0.21), rgba(210,225,245,0.085));
  border-color: rgba(255,255,255,0.32);
  box-shadow: inset 0 1px 5px rgba(0,0,0,0.13);
}
button.profile-card:focus, button.power-button:focus, button.tile:focus,
button.back-button:focus, button.choice:focus, button.small-action:focus { outline: none; }
button.power-button {
  border-radius: 10px;
  min-width: 38px;
  min-height: 38px;
  padding: 3px;
  background-color: transparent;
  background-image: none;
  border: 1px solid transparent;
  box-shadow: none;
}
.avatar {
  background-image: linear-gradient(145deg, #e8e9eb, #aeb3ba);
  color: #34383e;
  border: 1px solid rgba(255,255,255,0.42);
  border-radius: 12px;
  font-family: Inter, sans-serif;
  font-size: 17px;
  font-weight: 800;
}
.profile-name { color: #ffffff; font-family: Inter, sans-serif; font-size: 13px; font-weight: 700; }
.profile-meta { color: #c2c5ca; font-family: Inter, sans-serif; font-size: 9px; font-weight: 500; }
.profile-chevron { color: #c7cbd1; }
.home-layout { padding: 2px 14px 12px 14px; }
.connectivity-card {
  background-color: rgba(255,255,255,0.075);
  background-image: linear-gradient(145deg, rgba(255,255,255,0.11), rgba(255,255,255,0.035));
  border: 1px solid rgba(255,255,255,0.13);
  border-radius: 19px;
  padding: 9px 5px;
}
.connectivity-heading { color: #c7cbd1; font-family: Inter, sans-serif; font-size: 9px; font-weight: 700; letter-spacing: 0.8px; padding: 1px 2px 7px 2px; }
button.quick-control {
  color: #f5f5f7;
  background-color: rgba(255,255,255,0.065);
  background-image: none;
  border: 1px solid rgba(255,255,255,0.10);
  border-radius: 14px;
  min-height: 80px;
  padding: 8px 7px;
}
button.quick-control:hover, button.side-tile:hover {
  background-color: rgba(225,235,250,0.105);
  background-image: linear-gradient(145deg, rgba(255,255,255,0.19), rgba(210,225,245,0.055));
  border-color: rgba(255,255,255,0.27);
  box-shadow: inset 0 1px 0 rgba(255,255,255,0.13), 0 5px 18px rgba(0,0,0,0.16);
}
button.quick-control:active, button.side-tile:active {
  background-color: rgba(225,235,250,0.16);
  background-image: linear-gradient(145deg, rgba(255,255,255,0.21), rgba(210,225,245,0.085));
  border-color: rgba(255,255,255,0.32);
  box-shadow: inset 0 1px 5px rgba(0,0,0,0.13);
}
.quick-control image { color: #f5f5f7; }
.quick-control-title { color: #ffffff; font-family: Inter, sans-serif; font-size: 11px; font-weight: 700; }
.quick-control-state { color: #b9bdc4; font-family: Inter, sans-serif; font-size: 9px; }
button.side-tile {
  color: #f5f5f7;
  background-color: rgba(255,255,255,0.075);
  background-image: linear-gradient(145deg, rgba(255,255,255,0.13), rgba(255,255,255,0.035));
  border: 1px solid rgba(255,255,255,0.13);
  border-radius: 16px;
  min-height: 68px;
  padding: 8px 11px;
  box-shadow: 0 3px 12px rgba(0,0,0,0.13);
}
.side-tile-title { color: #ffffff; font-family: Inter, sans-serif; font-size: 11px; font-weight: 700; }
.side-tile-description { color: #b9bdc4; font-family: Inter, sans-serif; font-size: 9px; }
button.quick-control:focus, button.side-tile:focus { outline: none; }
.icon-badge {
  min-width: 40px;
  min-height: 40px;
  padding: 0;
  background-color: rgba(255,255,255,0.10);
  background-image: linear-gradient(145deg, rgba(255,255,255,0.17), rgba(255,255,255,0.055));
  border: 1px solid rgba(255,255,255,0.16);
  border-radius: 12px;
}
.icon-badge image { color: #ffffff; }
.tile-title { color: #ffffff; font-family: Inter, sans-serif; font-size: 12px; font-weight: 700; }
.tile-description { color: #b9bdc4; font-family: Inter, sans-serif; font-size: 10px; }
.tile-chevron { color: #aeb3bb; }
.footer { padding: 2px 18px 12px 18px; color: #969ca5; font-family: Inter, sans-serif; font-size: 9px; }
.page-header { padding: 15px 16px 10px 16px; }
button.back-button { border-radius: 12px; min-width: 36px; min-height: 36px; }
.page-title { color: #ffffff; font-family: Inter, sans-serif; font-size: 16px; font-weight: 700; }
button.choice { border-radius: 13px; padding: 9px 11px; }
button.small-action { border-radius: 11px; padding: 7px 11px; font-size: 10px; }
switch:checked { background-color: #aeb4bd; background-image: none; border-color: #d1d5da; }
switch slider { background-image: linear-gradient(to bottom, #ffffff, #d7d9dd); border: 1px solid rgba(20,24,30,0.35); }
.entry { background-color: rgba(12,14,18,0.62); color: #ffffff; }
scale trough { background-color: rgba(255,255,255,0.15); border: 1px solid rgba(255,255,255,0.08); border-radius: 99px; min-height: 8px; }
scale highlight { background-color: #d4d7dc; border-radius: 99px; }
scale slider { background-image: linear-gradient(to bottom, #ffffff, #d7d9dd); border: 1px solid rgba(20,24,30,0.42); border-radius: 99px; min-width: 19px; min-height: 19px; }
scale:focus { outline: none; }
scrolledwindow { background-color: transparent; }
"""


def run_cmd(args, timeout=3):
    try:
        result = subprocess.run(
            args, text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
            timeout=timeout, check=False
        )
        return result.returncode, result.stdout.strip(), result.stderr.strip()
    except (OSError, subprocess.TimeoutExpired) as exc:
        return 1, "", str(exc)


def command_text(args, fallback=""):
    code, out, _err = run_cmd(args)
    return out if code == 0 else fallback


def parse_wifi_rows():
    output = command_text([
        "nmcli", "-t", "--escape", "no", "-f",
        "IN-USE,SSID,SIGNAL,SECURITY", "device", "wifi", "list", "--rescan", "no"
    ])
    rows = []
    for line in output.splitlines():
        parts = line.split(":", 3)
        if len(parts) == 4:
            active, ssid, signal_level, security = parts
            if ssid:
                rows.append((active == "*", ssid, signal_level, security))
    return rows


def get_wifi_state():
    return command_text(["nmcli", "radio", "wifi"], "unknown").lower()


def get_bluetooth_state():
    output = command_text(["bluetoothctl", "show"])
    match = re.search(r"Powered:\s+(yes|no)", output, re.I)
    return match.group(1).lower() if match else "unknown"


def get_audio_volume(target):
    output = command_text(["wpctl", "get-volume", target])
    match = re.search(r"Volume:\s+([0-9.]+)", output)
    muted = "MUTED" in output
    return round(float(match.group(1)) * 100) if match else 0, muted


def get_display_info():
    output = command_text(["xrandr", "--query"])
    name = None
    current = None
    modes = []
    in_primary = False
    for line in output.splitlines():
        if " connected" in line:
            if in_primary:
                break
            fields = line.split()
            name = fields[0]
            in_primary = "primary" in line
            current_match = re.search(r"(\d+x\d+)\+\d+\+\d+", line)
            if current_match:
                current = current_match.group(1)
        elif in_primary and line[:1].isspace():
            match = re.match(r"\s+(\d+x\d+)", line)
            if match:
                mode = match.group(1)
                if mode not in modes:
                    modes.append(mode)
    return name, current, modes


def get_battery_info():
    capacity = "?"
    status = "Tidak diketahui"
    threshold = "?"
    try:
        capacity = Path("/sys/class/power_supply/BAT0/capacity").read_text().strip()
        status_raw = Path("/sys/class/power_supply/BAT0/status").read_text().strip()
        status = {
            "Charging": "Mengisi daya",
            "Discharging": "Menggunakan baterai",
            "Full": "Penuh",
            "Not charging": "Tidak mengisi",
        }.get(status_raw, status_raw)
        threshold = Path("/sys/class/power_supply/BAT0/charge_control_end_threshold").read_text().strip()
    except OSError:
        pass
    return capacity, status, threshold


class QuickCenter(Gtk.Window):
    TILES = [
        ("wifi", "network-wireless-symbolic", "Wi-Fi"),
        ("bluetooth", "bluetooth-active-symbolic", "Bluetooth"),
        ("sound", "audio-volume-high-symbolic", "Suara"),
        ("notifications", "notification-symbolic", "Notifikasi"),
        ("display", "video-display-symbolic", "Layar"),
        ("power", "battery-full-symbolic", "Daya"),
        ("system", "preferences-system-symbolic", "Sistem"),
    ]

    def __init__(self):
        super().__init__(title="Babeh")
        self.set_name("quick-center-window")
        self.get_style_context().add_class("control-center")
        self.set_default_size(440, 520)
        self.set_size_request(440, 520)
        self.set_resizable(False)
        self.set_decorated(False)
        self.set_keep_above(True)
        self.set_skip_taskbar_hint(True)
        self.set_skip_pager_hint(True)
        # Do not steal focus from the app underneath; mouse interaction remains enabled.
        self.set_accept_focus(False)
        self.set_focus_on_map(False)

        self.username = pwd.getpwuid(os.getuid()).pw_name
        gecos = pwd.getpwuid(os.getuid()).pw_gecos.split(",", 1)[0].strip()
        self.display_name = gecos or self.username.capitalize()
        self.set_title(self.display_name)
        self.hostname = socket.gethostname()
        self.pending_wifi_ssid = None
        self._slider_timers = {}
        self._x11 = None
        self._x_display = None
        self._root_window = None
        self._pointer_was_pressed = False
        self._escape_was_pressed = False
        self._escape_keycode = 0
        self._xwininfo = os.environ.get("XWININFO", "xwininfo")
        self._pidfile = os.environ.get("QUICK_CENTER_PIDFILE")

        try:
            self._x11 = ctypes.CDLL("libX11.so.6")
            self._x11.XOpenDisplay.argtypes = [ctypes.c_char_p]
            self._x11.XOpenDisplay.restype = ctypes.c_void_p
            self._x11.XDefaultRootWindow.argtypes = [ctypes.c_void_p]
            self._x11.XDefaultRootWindow.restype = ctypes.c_ulong
            self._x11.XQueryPointer.argtypes = [
                ctypes.c_void_p, ctypes.c_ulong,
                ctypes.POINTER(ctypes.c_ulong), ctypes.POINTER(ctypes.c_ulong),
                ctypes.POINTER(ctypes.c_int), ctypes.POINTER(ctypes.c_int),
                ctypes.POINTER(ctypes.c_int), ctypes.POINTER(ctypes.c_int),
                ctypes.POINTER(ctypes.c_uint),
            ]
            self._x11.XQueryPointer.restype = ctypes.c_int
            self._x11.XQueryKeymap.argtypes = [ctypes.c_void_p, ctypes.POINTER(ctypes.c_char)]
            self._x11.XKeysymToKeycode.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
            self._x11.XKeysymToKeycode.restype = ctypes.c_ubyte
            self._x11.XCloseDisplay.argtypes = [ctypes.c_void_p]
            self._x_display = self._x11.XOpenDisplay(None)
            if self._x_display:
                self._root_window = self._x11.XDefaultRootWindow(self._x_display)
                self._escape_keycode = self._x11.XKeysymToKeycode(self._x_display, Gdk.KEY_Escape)
        except (OSError, AttributeError):
            self._x11 = self._x_display = self._root_window = None

        screen = Gdk.Screen.get_default()
        if screen:
            visual = screen.get_rgba_visual()
            if visual:
                self.set_visual(visual)
                self.set_app_paintable(True)
            provider = Gtk.CssProvider()
            provider.load_from_data(CSS)
            Gtk.StyleContext.add_provider_for_screen(
                screen, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
            )

        self.shell = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        self.shell.get_style_context().add_class("panel-shell")
        self.add(self.shell)

        # Replace the content inside this same window for every submenu.
        # A plain GTK box avoids focus/transition quirks from Gtk.Stack under XFWM.
        self.content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        self.shell.pack_start(self.content, True, True, 0)
        self._active_detail_key = None
        self.content.pack_start(self.build_home(), True, True, 0)

        self.connect("destroy", self.on_destroy)
        self.show_all()
        self.present()
        GLib.idle_add(self.position_near_control_icons, screen)
        GLib.timeout_add(6, self.poll_global_clicks)

    def label(self, text, css, xalign=0):
        widget = Gtk.Label(label=text, xalign=xalign)
        widget.get_style_context().add_class(css)
        return widget

    def icon_badge(self, icon_name, size=48):
        badge = Gtk.Box()
        badge.set_size_request(size, size)
        badge.set_halign(Gtk.Align.CENTER)
        badge.set_hexpand(False)
        badge.set_vexpand(False)
        badge.set_valign(Gtk.Align.CENTER)
        badge.get_style_context().add_class("icon-badge")
        if icon_name == "bluetooth-active-symbolic":
            bluetooth_icon = Path(__file__).resolve().parent.parent / "assets/icons/macos/bluetooth.svg"
            image = Gtk.Image.new_from_file(str(bluetooth_icon))
            image.set_pixel_size(27)
        else:
            image = Gtk.Image.new_from_icon_name(icon_name, Gtk.IconSize.DIALOG)
            image.set_pixel_size(21)
        badge.pack_start(image, True, True, 0)
        return badge

    def current_summary(self, page):
        if page == "wifi":
            if get_wifi_state() != "enabled":
                return "Mati"
            active = next((row[1] for row in parse_wifi_rows() if row[0]), None)
            return active or "Tidak tersambung"
        if page == "bluetooth":
            return "Aktif" if get_bluetooth_state() == "yes" else "Mati"
        if page == "sound":
            value, muted = get_audio_volume("@DEFAULT_AUDIO_SINK@")
            return "Dibisukan" if muted else f"{value}%"
        if page == "notifications":
            return "Jangan Ganggu" if command_text(["xfconf-query", "-c", "xfce4-notifyd", "-p", "/do-not-disturb"], "false") == "true" else "Aktif"
        if page == "screenshot":
            return "Ambil tangkapan layar"
        if page == "display":
            _name, mode, _modes = get_display_info()
            return mode or "Layar internal"
        if page == "power":
            capacity, _status, _threshold = get_battery_info()
            return f"{capacity}% baterai"
        return socket.gethostname()

    def build_home(self):
        page = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)

        profile_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=9)
        profile_row.get_style_context().add_class("profile-row")
        profile = Gtk.Button()
        profile.get_style_context().add_class("profile-card")
        profile.set_relief(Gtk.ReliefStyle.NONE)
        row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
        avatar = Gtk.Label(label=self.display_name[:1].upper())
        avatar.set_size_request(36, 36)
        avatar.set_valign(Gtk.Align.CENTER)
        avatar.get_style_context().add_class("avatar")
        row.pack_start(avatar, False, False, 0)
        labels = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=5)
        labels.set_valign(Gtk.Align.CENTER)
        labels.pack_start(self.label(self.display_name, "profile-name"), False, False, 0)
        labels.pack_start(self.label(f"{self.username}@{self.hostname}", "profile-meta"), False, False, 0)
        row.pack_start(labels, True, True, 0)
        profile.add(row)
        profile.set_hexpand(True)
        profile.connect("clicked", lambda *_: GLib.idle_add(self.show_page, "profile"))
        profile_row.pack_start(profile, True, True, 0)

        power_button = Gtk.Button()
        power_button.get_style_context().add_class("power-button")
        power_button.set_relief(Gtk.ReliefStyle.NONE)
        power_button.set_tooltip_text("Matikan laptop")
        power_icon = Gtk.Image.new_from_icon_name("system-shutdown-symbolic", Gtk.IconSize.BUTTON)
        power_icon.set_pixel_size(18)
        power_button.add(power_icon)
        power_button.connect("clicked", self.show_shutdown_dialog)
        profile_row.pack_end(power_button, False, False, 0)
        page.pack_start(profile_row, False, False, 0)

        layout = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=4)
        layout.get_style_context().add_class("home-layout")
        layout.set_homogeneous(True)
        layout.set_size_request(-1, 210)

        left_card = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        left_card.get_style_context().add_class("connectivity-card")
        left_card.set_hexpand(True)
        left_card.set_vexpand(True)
        controls = Gtk.Grid(column_spacing=9, row_spacing=6)
        controls.set_column_homogeneous(True)
        controls.set_row_homogeneous(True)
        controls.set_vexpand(True)
        for index, (key, icon, title) in enumerate(self.TILES[:4]):
            button = Gtk.Button()
            button.get_style_context().add_class("quick-control")
            button.set_relief(Gtk.ReliefStyle.NONE)
            button.set_tooltip_text("Ambil tangkapan layar" if key == "screenshot" else f"Buka pengaturan {title.lower()}")
            content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
            content.set_halign(Gtk.Align.CENTER)
            content.set_valign(Gtk.Align.CENTER)
            content.pack_start(self.icon_badge(icon, 40), False, False, 0)
            content.pack_start(self.label(self.current_summary(key), "quick-control-state", 0.5), False, False, 0)
            button.add(content)
            button.connect("clicked", lambda _b, name=key: GLib.idle_add(self.show_page, name))
            controls.attach(button, index % 2, index // 2, 1, 1)
        left_card.pack_start(controls, True, True, 0)

        left_column = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        left_column.set_hexpand(True)
        left_column.set_vexpand(True)
        left_column.pack_start(left_card, True, True, 0)
        layout.pack_start(left_column, True, True, 0)

        right_column = Gtk.Grid(column_spacing=9, row_spacing=6)
        right_column.set_column_homogeneous(True)
        right_column.set_row_homogeneous(True)
        right_column.set_hexpand(True)
        right_column.set_vexpand(True)
        # Empat pintasan tambahan membentuk grid 2x2.
        right_tiles = [*self.TILES[4:7], ("screenshot", "applets-screenshooter-symbolic", "Screenshot")]
        for index, (key, icon, title) in enumerate(right_tiles):
            button = Gtk.Button()
            button.get_style_context().add_class("quick-control")
            button.set_relief(Gtk.ReliefStyle.NONE)
            button.set_tooltip_text("Ambil tangkapan layar" if key == "screenshot" else f"Buka pengaturan {title.lower()}")
            content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
            content.set_halign(Gtk.Align.CENTER)
            content.set_valign(Gtk.Align.CENTER)
            content.pack_start(self.icon_badge(icon, 40), False, False, 0)
            content.pack_start(self.label(title, "quick-control-state", 0.5), False, False, 0)
            button.add(content)
            if key == "screenshot":
                button.connect("clicked", lambda *_: self.launch_screenshot())
            else:
                button.connect("clicked", lambda _b, name=key: GLib.idle_add(self.show_page, name))
            # Dua kolom dan dua baris: setiap pintasan mendapat ruang yang sama.
            right_column.attach(button, index % 2, index // 2, 1, 1)
        layout.pack_start(right_column, True, True, 0)
        page.pack_start(layout, False, False, 0)

        # Delapan pintasan tambahan di bagian bawah (grid 4x2).
        shortcut_grid = Gtk.Grid(column_spacing=7, row_spacing=6)
        shortcut_grid.set_column_homogeneous(True)
        shortcut_grid.set_row_homogeneous(True)
        shortcut_grid.set_margin_start(14)
        shortcut_grid.set_margin_end(14)
        shortcut_grid.set_margin_top(2)
        shortcut_grid.set_margin_bottom(6)
        shortcuts = [
            ("airplane", "airplane-mode-symbolic", "Pesawat"),
            ("vpn", "network-vpn-symbolic", "VPN"),
            ("night-light", "weather-clear-night-symbolic", "Warna Malam"),
            ("lock", "system-lock-screen-symbolic", "Kunci Layar"),
            ("power-save", "battery-low-symbolic", "Hemat Daya"),
            ("settings", "preferences-system-symbolic", "Pengaturan"),
            ("files", "system-file-manager-symbolic", "Berkas"),
            ("terminal", "utilities-terminal-symbolic", "Terminal"),
        ]
        for index, (key, icon, title) in enumerate(shortcuts):
            button = Gtk.Button()
            button.get_style_context().add_class("quick-control")
            button.set_relief(Gtk.ReliefStyle.NONE)
            button.set_tooltip_text(title)
            content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=5)
            content.set_halign(Gtk.Align.CENTER)
            content.set_valign(Gtk.Align.CENTER)
            content.pack_start(self.icon_badge(icon, 30), False, False, 0)
            content.pack_start(self.label(title, "quick-control-state", 0.5), False, False, 0)
            button.add(content)
            actions = {
                "airplane": self.toggle_airplane_mode,
                "vpn": lambda: self.launch_app("nm-connection-editor"),
                "night-light": self.toggle_night_light,
                "lock": lambda: self.launch_app("xflock4"),
                "power-save": self.toggle_power_saver,
                "settings": lambda: self.launch_app("xfce4-settings-manager"),
                "files": lambda: self.launch_app("thunar"),
                "terminal": lambda: self.launch_app("xfce4-terminal"),
            }
            button.connect("clicked", lambda _b, action=actions[key]: action())
            shortcut_grid.attach(button, index % 4, index // 4, 1, 1)
        page.pack_start(shortcut_grid, False, False, 0)

        footer = Gtk.Box()
        footer.get_style_context().add_class("footer")
        footer.pack_start(Gtk.Label(label="NixOS  ·  XFCE", xalign=0), True, True, 0)
        footer.pack_end(Gtk.Label(label=" ", xalign=1), False, False, 0)
        page.pack_end(footer, False, False, 0)
        return page

    def launch_app(self, command):
        try:
            subprocess.Popen([command], stdin=subprocess.DEVNULL,
                             stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                             start_new_session=True)
        except OSError as exc:
            print(f"Tidak dapat menjalankan {command}: {exc}", flush=True)

    def toggle_airplane_mode(self):
        state = command_text(["nmcli", "radio", "wifi"], "enabled").strip().lower()
        run_cmd(["nmcli", "radio", "all", "off" if state == "enabled" else "on"])
        self.show_home()

    def toggle_night_light(self):
        output = command_text(["xrandr", "--query"])
        connected = re.findall(r"^(\S+) connected(?: primary)?", output, re.M)
        if not connected:
            return
        if not getattr(self, "_night_light_enabled", False):
            run_cmd(["xrandr", "--output", connected[0], "--gamma", "1:0.86:0.72"])
            self._night_light_enabled = True
        else:
            run_cmd(["xrandr", "--output", connected[0], "--gamma", "1:1:1"])
            self._night_light_enabled = False

    def toggle_power_saver(self):
        current = command_text(["powerprofilesctl", "get"], "balanced").strip()
        target = "balanced" if current == "power-saver" else "power-saver"
        run_cmd(["powerprofilesctl", "set", target])
        self.show_home()

    def launch_screenshot(self):
        subprocess.Popen(["xfce4-screenshooter"], stdin=subprocess.DEVNULL,
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                         start_new_session=True)
        self.destroy()

    def show_home(self):
        for child in self.content.get_children():
            self.content.remove(child)
        self._active_detail_key = None
        self.content.pack_start(self.build_home(), True, True, 0)
        self.content.show_all()
        return GLib.SOURCE_REMOVE

    def show_page(self, key):
        page_names = {
            "wifi": "Wi-Fi", "bluetooth": "Bluetooth", "sound": "Suara",
            "notifications": "Notifikasi", "display": "Layar", "power": "Daya", "system": "Sistem",
            "profile": "Profil pengguna",
        }
        self.set_title(f"Babeh — {page_names.get(key, 'Sistem')}")
        for child in self.content.get_children():
            self.content.remove(child)
        self._active_detail_key = key
        self.content.pack_start(self.build_detail(key), True, True, 0)
        self.content.show_all()

    def show_home(self):
        self.set_title("Babeh")
        for child in self.content.get_children():
            self.content.remove(child)
        self._active_detail_key = None
        self.content.pack_start(self.build_home(), True, True, 0)
        self.content.show_all()

    def page_layout(self, title, subtitle):
        page = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        header = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=12)
        header.get_style_context().add_class("page-header")
        back = Gtk.Button.new_from_icon_name("go-previous-symbolic", Gtk.IconSize.BUTTON)
        back.get_style_context().add_class("back-button")
        back.connect("clicked", lambda *_: GLib.idle_add(self.show_home))
        header.pack_start(back, False, False, 0)
        title_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        title_box.set_valign(Gtk.Align.CENTER)
        title_box.pack_start(self.label(title, "page-title"), False, False, 0)
        title_box.pack_start(self.label(subtitle, "page-subtitle"), False, False, 0)
        header.pack_start(title_box, True, True, 0)
        page.pack_start(header, False, False, 0)

        scroll = Gtk.ScrolledWindow()
        scroll.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        scroll.set_shadow_type(Gtk.ShadowType.NONE)
        body = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        body.get_style_context().add_class("page-body")
        scroll.add(body)
        page.pack_start(scroll, True, True, 0)
        return page, body

    def section(self, body, title):
        body.pack_start(self.label(title.upper(), "section-title"), False, False, 0)

    def info_row(self, body, title, detail, icon=None):
        row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        row.get_style_context().add_class("control-row")
        if icon:
            row.pack_start(Gtk.Image.new_from_icon_name(icon, Gtk.IconSize.BUTTON), False, False, 0)
        labels = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        labels.pack_start(self.label(title, "control-title"), False, False, 0)
        labels.pack_start(self.label(detail, "control-detail"), False, False, 0)
        row.pack_start(labels, True, True, 0)
        body.pack_start(row, False, False, 0)
        return row

    def toggle_row(self, body, title, detail, active, callback):
        row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        row.get_style_context().add_class("control-row")
        labels = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=4)
        labels.pack_start(self.label(title, "control-title"), False, False, 0)
        labels.pack_start(self.label(detail, "control-detail"), False, False, 0)
        row.pack_start(labels, True, True, 0)
        toggle = Gtk.Switch()
        toggle.set_active(active)
        toggle.set_valign(Gtk.Align.CENTER)
        toggle.connect("state-set", lambda _w, state: self.run_toggle(callback, state))
        row.pack_end(toggle, False, False, 0)
        body.pack_start(row, False, False, 0)
        return toggle

    def run_toggle(self, callback, state):
        callback(bool(state))
        GLib.timeout_add(260, self.refresh_current_page)
        return False

    def choice_button(self, body, title, detail, callback, active=False):
        button = Gtk.Button()
        button.get_style_context().add_class("choice")
        if active:
            button.get_style_context().add_class("active")
        row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        labels = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=3)
        labels.pack_start(self.label(title, "control-title"), False, False, 0)
        if detail:
            labels.pack_start(self.label(detail, "control-detail"), False, False, 0)
        row.pack_start(labels, True, True, 0)
        button.add(row)
        button.connect("clicked", lambda *_: callback())
        body.pack_start(button, False, False, 0)
        return button

    def small_button(self, title, callback):
        button = Gtk.Button(label=title)
        button.get_style_context().add_class("small-action")
        button.connect("clicked", lambda *_: callback())
        return button

    def scale_row(self, body, title, detail, value, callback, key):
        row = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=7)
        row.get_style_context().add_class("control-row")
        row.pack_start(self.label(title, "control-title"), False, False, 0)
        row.pack_start(self.label(detail, "control-detail"), False, False, 0)
        scale = Gtk.Scale.new_with_range(Gtk.Orientation.HORIZONTAL, 0, 100, 1)
        scale.set_draw_value(True)
        scale.set_value_pos(Gtk.PositionType.RIGHT)
        scale.set_digits(0)
        scale.set_hexpand(True)
        scale.set_size_request(300, 34)
        scale.set_value(value)
        scale.connect("value-changed", lambda widget: self.schedule_slider(key, round(widget.get_value()), callback))
        row.pack_start(scale, False, False, 0)
        body.pack_start(row, False, False, 0)
        return scale

    def schedule_slider(self, key, value, callback):
        old = self._slider_timers.pop(key, None)
        if old:
            GLib.source_remove(old)
        self._slider_timers[key] = GLib.timeout_add(150, self.apply_slider, key, value, callback)

    def apply_slider(self, key, value, callback):
        self._slider_timers.pop(key, None)
        callback(value)
        return GLib.SOURCE_REMOVE

    def status_note(self, body, text):
        body.pack_start(self.label(text, "status-note"), False, False, 0)

    def refresh_current_page(self):
        key = self._active_detail_key
        if key:
            self.show_page(key)
        return GLib.SOURCE_REMOVE

    def build_detail(self, key):
        self._active_detail_key = key
        titles = {
            "wifi": ("Wi-Fi", "Jaringan nirkabel"),
            "bluetooth": ("Bluetooth", "Perangkat di sekitar"),
            "sound": ("Suara", "Output dan mikrofon"),
            "notifications": ("Notifikasi", "Pusat notifikasi dan mode Jangan Ganggu"),
            "display": ("Layar", "Tampilan perangkat"),
            "power": ("Daya", "Baterai dan profil daya"),
            "system": ("Sistem", "Informasi perangkat"),
            "profile": ("Profil pengguna", "Akun sesi ini"),
        }
        title, subtitle = titles.get(key, ("Sistem", "Informasi perangkat"))
        page, body = self.page_layout(title, subtitle)

        if key == "wifi":
            self.build_wifi(body)
        elif key == "bluetooth":
            self.build_bluetooth(body)
        elif key == "sound":
            self.build_sound(body)
        elif key == "notifications":
            self.build_notifications(body)
        elif key == "display":
            self.build_display(body)
        elif key == "power":
            self.build_power(body)
        elif key == "profile":
            self.build_profile(body)
        else:
            self.build_system(body)
        return page

    def build_wifi(self, body):
        enabled = get_wifi_state() == "enabled"
        rows = parse_wifi_rows()
        active = next((r[1] for r in rows if r[0]), "Belum tersambung")
        self.section(body, "Jaringan")
        self.toggle_row(body, "Wi-Fi", "Aktifkan atau matikan jaringan nirkabel", enabled,
                        lambda state: run_cmd(["nmcli", "radio", "wifi", "on" if state else "off"]))
        self.info_row(body, "Terhubung", active, "network-wireless-symbolic")
        action_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        action_row.pack_start(self.small_button("Pindai ulang", self.rescan_wifi), True, True, 0)
        body.pack_start(action_row, False, False, 0)

        if self.pending_wifi_ssid:
            self.section(body, "Sambungkan ke jaringan")
            self.info_row(body, self.pending_wifi_ssid, "Masukkan kata sandi jaringan")
            entry = Gtk.Entry()
            entry.set_visibility(False)
            entry.set_placeholder_text("Kata sandi Wi-Fi")
            entry.get_style_context().add_class("entry")
            body.pack_start(entry, False, False, 0)
            note = self.label("", "status-note")
            body.pack_start(note, False, False, 0)

            def connect_wifi(*_args):
                password = entry.get_text()
                code, _out, err = run_cmd(["nmcli", "--wait", "15", "device", "wifi", "connect",
                                           self.pending_wifi_ssid, "password", password], timeout=18)
                if code == 0:
                    self.pending_wifi_ssid = None
                    GLib.idle_add(self.show_page, "wifi")
                else:
                    note.set_text(err or "Tidak dapat tersambung. Periksa kata sandi.")
            button = self.small_button("Sambungkan", connect_wifi)
            body.pack_start(button, False, False, 0)

        self.section(body, "Jaringan tersedia")
        if not enabled:
            self.status_note(body, "Aktifkan Wi-Fi untuk melihat jaringan di sekitar.")
            return
        saved = command_text(["nmcli", "-t", "--escape", "no", "-f", "NAME,TYPE", "connection", "show"])
        saved_names = {
            line.split(":", 1)[0] for line in saved.splitlines()
            if ":" in line and "802-11-wireless" in line
        }
        shown = set()
        for is_active, ssid, signal_level, security in rows:
            if ssid in shown:
                continue
            shown.add(ssid)
            connected = is_active
            detail = "Terhubung" if connected else f"Sinyal {signal_level}%  ·  {security or 'Terbuka'}"
            if ssid in saved_names and not connected:
                detail = f"Tersimpan  ·  {detail}"
            def connect(ssid=ssid, security=security):
                if ssid in saved_names:
                    run_cmd(["nmcli", "--wait", "15", "connection", "up", "id", ssid], timeout=18)
                    GLib.idle_add(self.show_page, "wifi")
                elif not security or security == "--":
                    run_cmd(["nmcli", "--wait", "15", "device", "wifi", "connect", ssid], timeout=18)
                    GLib.idle_add(self.show_page, "wifi")
                else:
                    self.pending_wifi_ssid = ssid
                    GLib.idle_add(self.show_page, "wifi")
            self.choice_button(body, ssid, detail, connect, connected)
        if not shown:
            self.status_note(body, "Belum ada jaringan yang ditemukan.")

    def rescan_wifi(self):
        run_cmd(["nmcli", "device", "wifi", "rescan"], timeout=5)
        GLib.timeout_add(1000, self.refresh_current_page)

    def build_bluetooth(self, body):
        powered = get_bluetooth_state() == "yes"
        self.section(body, "Koneksi")
        self.toggle_row(body, "Bluetooth", "Aktifkan atau matikan Bluetooth", powered,
                        lambda state: run_cmd(["bluetoothctl", "power", "on" if state else "off"]))
        scan_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        scan_row.pack_start(self.small_button("Cari perangkat", self.scan_bluetooth), True, True, 0)
        scan_row.pack_start(self.small_button("Segarkan", lambda: self.show_page("bluetooth")), True, True, 0)
        body.pack_start(scan_row, False, False, 0)
        self.section(body, "Perangkat dipasangkan")
        if not powered:
            self.status_note(body, "Aktifkan Bluetooth untuk melihat perangkat.")
            return
        devices = command_text(["bluetoothctl", "devices", "Paired"])
        device_rows = []
        for line in devices.splitlines():
            match = re.match(r"Device\s+([0-9A-F:]{17})\s+(.+)", line)
            if match:
                device_rows.append((match.group(1), match.group(2)))
        if not device_rows:
            self.status_note(body, "Belum ada perangkat yang dipasangkan.")
        for mac, name in device_rows:
            info = command_text(["bluetoothctl", "info", mac])
            connected = bool(re.search(r"Connected:\s+yes", info, re.I))
            self.choice_button(
                body, name, "Terhubung" if connected else "Tersimpan",
                lambda address=mac, is_connected=connected: self.bluetooth_action(address, is_connected),
                connected
            )

    def bluetooth_action(self, mac, connected):
        run_cmd(["bluetoothctl", "disconnect" if connected else "connect", mac], timeout=8)
        GLib.timeout_add(500, self.refresh_current_page)

    def scan_bluetooth(self):
        subprocess.Popen(["bluetoothctl", "scan", "on"], stdout=subprocess.DEVNULL,
                         stderr=subprocess.DEVNULL, stdin=subprocess.DEVNULL)
        GLib.timeout_add(3500, self.refresh_current_page)

    def build_notifications(self, body):
        dnd = command_text(["xfconf-query", "-c", "xfce4-notifyd", "-p", "/do-not-disturb"], "false") == "true"
        self.section(body, "Pusat notifikasi")
        self.toggle_row(
            body, "Jangan Ganggu", "Bisukan banner notifikasi sampai dimatikan kembali", dnd,
            lambda state: run_cmd(["xfconf-query", "-c", "xfce4-notifyd", "-p", "/do-not-disturb", "-s", "true" if state else "false"])
        )
        self.info_row(body, "Riwayat notifikasi", "Notifikasi yang terlewat tetap tersimpan di log XFCE", "notification-symbolic")
        self.status_note(body, "Ikon notifikasi di bar atas membuka halaman ini secara langsung.")

    def build_sound(self, body):
        sink_volume, sink_muted = get_audio_volume("@DEFAULT_AUDIO_SINK@")
        source_volume, source_muted = get_audio_volume("@DEFAULT_AUDIO_SOURCE@")
        self.section(body, "Output")
        self.info_row(body, "Perangkat keluaran", "Perangkat audio utama", "audio-speakers-symbolic")
        self.toggle_row(body, "Bisukan suara", "Matikan atau aktifkan audio keluaran", sink_muted,
                        lambda state: run_cmd(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "1" if state else "0"]))
        self.scale_row(body, "Volume keluaran", "Atur tingkat suara speaker atau headphone",
                       sink_volume, lambda value: run_cmd(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", f"{value}%"]),
                       "sink")
        self.section(body, "Mikrofon")
        self.toggle_row(body, "Bisukan mikrofon", "Kontrol masukan suara", source_muted,
                        lambda state: run_cmd(["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "1" if state else "0"]))
        self.scale_row(body, "Volume mikrofon", "Atur tingkat masukan suara",
                       source_volume, lambda value: run_cmd(["wpctl", "set-volume", "@DEFAULT_AUDIO_SOURCE@", f"{value}%"]),
                       "source")

    def build_display(self, body):
        name, current, modes = get_display_info()
        self.section(body, "Layar utama")
        self.info_row(body, name or "Layar internal", current or "Resolusi tidak diketahui",
                      "video-display-symbolic")
        self.section(body, "Resolusi")
        for mode in modes:
            self.choice_button(body, mode, "Sedang digunakan" if mode == current else "Ubah resolusi",
                               lambda selected=mode, output=name: self.set_resolution(output, selected),
                               mode == current)
        self.status_note(body, "Perubahan resolusi diterapkan langsung tanpa membuka jendela lain.")

    def set_resolution(self, output, mode):
        if output:
            run_cmd(["xrandr", "--output", output, "--mode", mode])
            GLib.timeout_add(500, self.refresh_current_page)

    def build_power(self, body):
        capacity, status, threshold = get_battery_info()
        profile = command_text(["powerprofilesctl", "get"], "unknown")
        self.section(body, "Baterai")
        self.info_row(body, f"{capacity}%", status, "battery-full-symbolic")
        self.info_row(body, f"Batas pengisian {threshold}%", "Batas pengisian ASUS tersimpan", "battery-full-charged-symbolic")
        self.section(body, "Mode daya")
        self.status_note(body, f"Mode saat ini: {profile}")
        for name, description in [
            ("power-saver", "Mengutamakan daya tahan baterai"),
            ("balanced", "Keseimbangan performa dan daya"),
            ("performance", "Performa maksimal saat diperlukan"),
        ]:
            self.choice_button(body, name.replace("-", " ").title(), description,
                               lambda value=name: self.set_power_profile(value),
                               name == profile)

    def set_power_profile(self, profile):
        run_cmd(["powerprofilesctl", "set", profile])
        GLib.timeout_add(250, self.refresh_current_page)

    def show_shutdown_dialog(self, *_args):
        dialog = Gtk.MessageDialog(
            transient_for=self,
            modal=True,
            destroy_with_parent=True,
            message_type=Gtk.MessageType.WARNING,
            buttons=Gtk.ButtonsType.NONE,
            text="Matikan laptop?",
        )
        dialog.format_secondary_text("Semua aplikasi akan ditutup dan sesi kerja akan diakhiri.")
        dialog.add_button("Batal", Gtk.ResponseType.CANCEL)
        shutdown = dialog.add_button("Matikan", Gtk.ResponseType.ACCEPT)
        shutdown.get_style_context().add_class("destructive-action")
        dialog.set_default_response(Gtk.ResponseType.CANCEL)
        response = dialog.run()
        dialog.destroy()
        if response == Gtk.ResponseType.ACCEPT:
            subprocess.Popen(["systemctl", "poweroff"],
                             stdin=subprocess.DEVNULL,
                             stdout=subprocess.DEVNULL,
                             stderr=subprocess.DEVNULL,
                             start_new_session=True)

    def build_profile(self, body):
        self.section(body, "Akun")
        self.info_row(body, self.display_name, "Nama tampilan", "avatar-default-symbolic")
        self.info_row(body, self.username, "Nama pengguna", "system-users-symbolic")
        self.info_row(body, self.hostname, "Nama perangkat", "computer-symbolic")
        self.section(body, "Sesi")
        self.info_row(body, "XFCE", "Lingkungan desktop aktif", "preferences-desktop-display-symbolic")
        self.info_row(body, "NixOS", "Sistem operasi", "nix-snowflake-white")

    def build_system(self, body):
        pretty_name = "NixOS"
        try:
            for line in Path("/etc/os-release").read_text().splitlines():
                if line.startswith("PRETTY_NAME="):
                    pretty_name = line.split("=", 1)[1].strip().strip('"')
                    break
        except OSError:
            pass
        self.section(body, "Perangkat")
        self.info_row(body, self.hostname, "Nama perangkat", "computer-symbolic")
        self.info_row(body, pretty_name, "Sistem operasi", "nix-snowflake-white")
        self.info_row(body, platform.release(), "Kernel Linux", "computer-symbolic")
        self.info_row(body, "XFCE", "Lingkungan desktop", "preferences-desktop-display-symbolic")
        self.section(body, "Pengguna")
        self.info_row(body, self.display_name, f"{self.username}@{self.hostname}", "avatar-default-symbolic")

    def position_near_control_icons(self, screen):
        if screen is None:
            return GLib.SOURCE_REMOVE
        width = self.get_allocated_width()
        if width <= 1:
            width, _height = self.get_size()
        x = max(8, screen.get_width() - width - 12)
        self.move(x, 43)
        return GLib.SOURCE_REMOVE

    def is_applet_popup_at(self, x, y):
        try:
            output = subprocess.check_output(
                [self._xwininfo, "-root", "-tree"], text=True,
                stderr=subprocess.DEVNULL, timeout=0.25
            )
        except (OSError, subprocess.SubprocessError):
            return False
        pattern = re.compile(
            r'^\s{5}(0x[0-9a-fA-F]+) "([^"]*)": \("([^"]*)" "([^"]*)"\)\s+'
            r'(\d+)x(\d+)([+-]-?\d+)([+-]-?\d+)'
        )
        known = ("networkmanager", "nm-applet", "blueman", "pulse", "volume",
                 "notification", "notify", "statusnotifier")
        width = Gdk.Screen.get_default().get_width()
        for line in output.splitlines():
            match = pattern.match(line)
            if not match:
                continue
            _wid, title, instance, wm_class, w, h, left, top = match.groups()
            w, h = int(w), int(h)
            left, top = int(left[1:]), int(top[1:])
            if w < 80 or h < 50:
                continue
            identity = f"{title} {instance} {wm_class}".lower()
            known_applet = any(token in identity for token in known)
            generic_popup = (
                wm_class.lower() == "wrapper-2.0"
                and left >= int(width * 0.62)
                and -20 <= top <= 520
                and 120 <= w <= 700 and 80 <= h <= 700
            )
            if (known_applet or generic_popup) and left <= x < left + w and top <= y < top + h:
                return True
        return False

    def poll_global_clicks(self):
        if not self._x_display or not self._x11 or not self._root_window:
            return GLib.SOURCE_CONTINUE
        root_ret = ctypes.c_ulong()
        child_ret = ctypes.c_ulong()
        root_x, root_y, win_x, win_y = (ctypes.c_int() for _ in range(4))
        mask = ctypes.c_uint()
        ok = self._x11.XQueryPointer(
            self._x_display, self._root_window,
            ctypes.byref(root_ret), ctypes.byref(child_ret),
            ctypes.byref(root_x), ctypes.byref(root_y),
            ctypes.byref(win_x), ctypes.byref(win_y), ctypes.byref(mask),
        )
        if not ok:
            return GLib.SOURCE_CONTINUE

        if self._escape_keycode:
            keymap = ctypes.create_string_buffer(32)
            self._x11.XQueryKeymap(self._x_display, ctypes.cast(keymap, ctypes.POINTER(ctypes.c_char)))
            byte_index = self._escape_keycode >> 3
            bit_index = self._escape_keycode & 7
            escape_pressed = bool(keymap.raw[byte_index] & (1 << bit_index))
            if escape_pressed and not self._escape_was_pressed:
                self.destroy()
                return GLib.SOURCE_REMOVE
            self._escape_was_pressed = escape_pressed

        button_mask = (1 << 8) | (1 << 9) | (1 << 10) | (1 << 11) | (1 << 12)
        pressed = bool(mask.value & button_mask)
        new_click = pressed and not self._pointer_was_pressed
        self._pointer_was_pressed = pressed
        if new_click:
            x, y = root_x.value, root_y.value
            # The popup is intentionally pinned to the upper-right corner.
            # Use the same screen-space geometry as position_near_control_icons;
            # GTK's frame/client origins differ under XFWM for undecorated windows.
            screen = Gdk.Screen.get_default()
            ww, wh = self.get_size()
            screen_width = screen.get_width() if screen else 1920
            wx, wy = max(8, screen_width - ww - 12), 43
            inside = wx <= x < wx + ww and wy <= y < wy + wh
            # Top bar clicks and its popovers are explicitly exempt from outside-dismiss.
            in_top_bar = 0 <= y < 48
            in_applet = self.is_applet_popup_at(x, y)
            if not inside and not in_top_bar and not in_applet:
                self.destroy()
                return GLib.SOURCE_REMOVE
        return GLib.SOURCE_CONTINUE

    def on_destroy(self, *_args):
        for source in self._slider_timers.values():
            GLib.source_remove(source)
        if self._x_display and self._x11:
            self._x11.XCloseDisplay(self._x_display)
            self._x_display = None
        if self._pidfile:
            try:
                if Path(self._pidfile).read_text().strip() == str(os.getpid()):
                    Path(self._pidfile).unlink(missing_ok=True)
            except OSError:
                pass
        Gtk.main_quit()


if __name__ == "__main__":
    app = QuickCenter()
    signal.signal(signal.SIGUSR1, lambda *_args: GLib.idle_add(app.destroy))
    requested_page = sys.argv[1] if len(sys.argv) > 1 else ""
    if requested_page in {"wifi", "bluetooth", "sound", "notifications", "power"}:
        app.show_page(requested_page)
    Gtk.main()
