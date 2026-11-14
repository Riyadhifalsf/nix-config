{ pkgs, ... }:

let
  whiteSurTheme = (pkgs.whitesur-gtk-theme.override {
    colorVariants = [ "Dark" ];
    iconVariant = "gnome";
    panelOpacity = "45";
    panelSize = "default";
  }).overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      # WhiteSur GTK3/GTK4 title buttons are PNGs embedded into gtk.gresource.
      # Recolor only the close-button palette; leave image dimensions, indexes,
      # alpha/transparency, and the yellow/green assets untouched.
      ${pkgs.python3}/bin/python3 - <<'PYPNG'
import struct
import zlib
from pathlib import Path

asset_dir = Path("src/assets/gtk/windows-assets/titlebutton")
files = sorted(asset_dir.glob("titlebutton-close*.png"))
if not files:
    raise SystemExit(f"No WhiteSur close-button PNG assets found in {asset_dir}")

signature = b"\x89PNG\r\n\x1a\n"
patched = 0
for path in files:
    raw = path.read_bytes()
    if not raw.startswith(signature):
        raise SystemExit(f"Not a PNG: {path}")
    out = bytearray(signature)
    offset = len(signature)
    palette_found = False
    while offset < len(raw):
        length = struct.unpack(">I", raw[offset:offset + 4])[0]
        kind = raw[offset + 4:offset + 8]
        payload = raw[offset + 8:offset + 8 + length]
        if kind == b"PLTE":
            if length == 0 or length % 3:
                raise SystemExit(f"Invalid PNG palette: {path}")
            # Near-black graphite so the dot remains discernible on dark chrome.
            payload = bytes((28, 29, 31)) * (length // 3)
            palette_found = True
        crc = zlib.crc32(kind + payload) & 0xffffffff
        out.extend(struct.pack(">I", len(payload)))
        out.extend(kind)
        out.extend(payload)
        out.extend(struct.pack(">I", crc))
        offset += length + 12
    if not palette_found:
        raise SystemExit(f"No indexed-color palette found: {path}")
    path.write_bytes(out)
    patched += 1

print(f"Recolored {patched} WhiteSur close-button PNG states to black; geometry and alpha preserved.")
if patched < 3:
    raise SystemExit("Unexpectedly few close-button states were patched.")
PYPNG
    '';
    postInstall = (old.postInstall or "") + ''
      mkdir -p "$out/share/themes/WhiteSur-Dark/gnome-shell/assets"
      cat > "$out/share/themes/WhiteSur-Dark/gnome-shell/assets/activities.svg" <<'NIXLOGO'
<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
  <g fill="none" stroke="#ffffff" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round">
    <path d="M24 5v38 M7.55 14.5l32.9 19 M7.55 33.5l32.9-19"/>
    <path d="M24 5l-4 5m4-5 4 5 M24 43l-4-5m4 5 4-5"/>
    <path d="M7.55 14.5l6.5.5m-6.5-.5 2.5 6 M40.45 33.5l-6.5-.5m6.5.5-2.5-6"/>
    <path d="M7.55 33.5l2.5-6m-2.5 6 6.5-.5 M40.45 14.5l-2.5 6m2.5-6-6.5.5"/>
  </g>
</svg>
NIXLOGO
    '';
  });


in
{
  services.xserver.enable = true;
  services.xserver.desktopManager.gnome.enable = true;

  # Expose Balanced / Power Saver / Performance profiles in GNOME Quick Settings.
  services.power-profiles-daemon.enable = true;

  # Traditional scrolling and a macOS-inspired pointer / desktop theme.
  services.libinput.enable = true;
  services.libinput.touchpad.naturalScrolling = true;

  environment.systemPackages = [
    whiteSurTheme
    pkgs.whitesur-icon-theme
    pkgs.whitesur-cursors
    pkgs.bibata-cursors
    pkgs.gnomeExtensions.user-themes
  ];
}
