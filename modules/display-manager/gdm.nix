{ lib, ... }:

let
  gdmWallpaper = "file:///etc/gdm-background.jpg";
in
{
  services.xserver.displayManager.gdm.enable = true;

  # Keep the greeter image in the Nix configuration and install it read-only
  # so GDM can access it before the user session starts.
  environment.etc."gdm-background.jpg".source = ../../assets/gdm-background.jpg;

  # Prepend custom settings to the stock GDM greeter defaults.
  programs.dconf.profiles.gdm.databases = lib.mkBefore [
    {
      settings = {
        "org/gnome/desktop/background" = {
          picture-uri = gdmWallpaper;
          picture-uri-dark = gdmWallpaper;
          picture-options = "zoom";
        };

        "org/gnome/desktop/screensaver" = {
          picture-uri = gdmWallpaper;
          picture-options = "zoom";
        };

        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          gtk-theme = "WhiteSur-Dark";
          icon-theme = "WhiteSur-dark";
          cursor-theme = "Bibata-Modern-Ice";
          cursor-size = lib.gvariant.mkInt32 24;
        };

        "org/gnome/settings-daemon/plugins/power" = {
          sleep-inactive-ac-type = "nothing";
          sleep-inactive-ac-timeout = lib.gvariant.mkInt32 0;
          sleep-inactive-battery-type = "nothing";
          sleep-inactive-battery-timeout = lib.gvariant.mkInt32 0;
        };
      };
    }
  ];
}
