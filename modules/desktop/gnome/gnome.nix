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
  services.libinput.touchpad.naturalScrolling = true;

  environment.systemPackages = [
    whiteSurTheme
    pkgs.whitesur-icon-theme
    pkgs.whitesur-cursors
    pkgs.bibata-cursors
    pkgs.gnomeExtensions.user-themes
  ];
}
