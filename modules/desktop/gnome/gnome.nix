{ pkgs, ... }:

let
  whiteSurTheme = (pkgs.whitesur-gtk-theme.override {
    colorVariants = [ "Dark" ];
    iconVariant = "gnome";
    panelOpacity = "45";
    panelSize = "default";
  }).overrideAttrs (old: {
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
