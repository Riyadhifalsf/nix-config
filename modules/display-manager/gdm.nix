{ lib, ... }:

let
  blueWallpaper = "file:///etc/wallpaper-blue-night.jpg";
in
{
  services.xserver.displayManager.gdm.enable = true;

  # The image is installed read-only in /etc so both GDM and the user
  # session can read it before /home is unlocked or mounted.
  environment.etc."wallpaper-blue-night.jpg".source =
    ../../home-manager/config/assets/wallpaper-blue-night.jpg;

  # Prepend custom settings to the stock GDM greeter defaults.
  programs.dconf.profiles.gdm.databases = lib.mkBefore [
    {
      settings = {
        "org/gnome/desktop/background" = {
          picture-uri = blueWallpaper;
          picture-uri-dark = blueWallpaper;
          picture-options = "zoom";
        };

        "org/gnome/desktop/screensaver" = {
          picture-uri = blueWallpaper;
          picture-options = "zoom";
        };

        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          gtk-theme = "WhiteSur-Dark";
          icon-theme = "WhiteSur-dark";
          cursor-theme = "WhiteSur-cursors";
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
