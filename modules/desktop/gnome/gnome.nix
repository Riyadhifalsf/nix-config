{ pkgs, ... }:

let
  whiteSurTheme = pkgs.whitesur-gtk-theme.override {
    colorVariants = [ "Dark" ];
    iconVariant = "apple";
    panelOpacity = "45";
    panelSize = "default";
  };
in
{
  services.xserver.enable = true;
  services.xserver.desktopManager.gnome.enable = true;

  # Expose Balanced / Power Saver / Performance profiles in GNOME Quick Settings.
  services.power-profiles-daemon.enable = true;

  # Traditional scrolling and a macOS-inspired pointer / desktop theme.
  services.libinput.enable = true;
  services.libinput.touchpad.naturalScrolling = false;

  # Install theme assets and GNOME Shell extensions system-wide so the
  # greeter and the logged-in desktop can both access them.
  environment.systemPackages = [
    whiteSurTheme
    pkgs.whitesur-icon-theme
    pkgs.whitesur-cursors
    pkgs.gnomeExtensions.user-themes
    pkgs.gnomeExtensions.dash-to-dock
  ];
}
