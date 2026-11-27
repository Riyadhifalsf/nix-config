{pkgs, ...}: let
  whiteSurTheme = pkgs.callPackage ../../../packages/themes/whitesur-gtk.nix {};
in {
  services.xserver.enable = true;
  services.xserver.desktopManager.gnome.enable = true;

  # Expose Balanced / Power Saver / Performance profiles in GNOME Quick Settings.
  services.power-profiles-daemon.enable = true;

  # Traditional scrolling and a macOS-inspired pointer / desktop theme.
  services.libinput.enable = true;
  services.libinput.touchpad.naturalScrolling = true;

  # These assets must be system-visible because GDM uses the same theme
  # before the user Home Manager session has started.
  environment.systemPackages = [
    whiteSurTheme
    pkgs.whitesur-icon-theme
    pkgs.bibata-cursors
  ];
}
