{ pkgs, ... }:

let
  whiteSurTheme = pkgs.whitesur-gtk-theme.override {
    colorVariants = [ "Dark" ];
    iconVariant = "apple";
    panelOpacity = "45";
    panelSize = "default";
  };

  desktopCommanderExtension = pkgs.stdenvNoCC.mkDerivation {
    pname = "desktop-commander-quick-settings";
    version = "1.0.0";
    src = ../../../extensions/desktop-commander-toggle;
    dontBuild = true;
    installPhase = ''
      mkdir -p $out/share/gnome-shell/extensions/desktop-commander-toggle@babeh
      cp metadata.json extension.js $out/share/gnome-shell/extensions/desktop-commander-toggle@babeh/
    '';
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

  # Install the custom extension system-wide so GNOME Shell discovers it
  # reliably alongside the built-in extensions.
  environment.systemPackages = [
    whiteSurTheme
    pkgs.whitesur-icon-theme
    pkgs.whitesur-cursors
    pkgs.gnomeExtensions.user-themes
    desktopCommanderExtension
  ];
}
