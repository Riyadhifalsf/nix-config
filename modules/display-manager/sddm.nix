# SDDM with the blue Astronaut theme; Qt 6 is required by the theme.
{ pkgs, ... }:
let
  # Keep the upstream Astronaut artwork and tune the login controls to blue.
  astronautTheme = pkgs.sddm-astronaut.override {
    themeConfig = {
      MainColor = "#EAF4FF";
      AccentColor = "#4A90E2";
      BackgroundColor = "#081B33";
      PartialBlur = "true";
      FullBlur = "false";
      BlurRadius = "65";
      HaveFormBackground = "false";
      RoundCorners = "22";
      Font = "Open Sans";
    };
  };
in
{
  services.xserver.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "${astronautTheme}/share/sddm/themes/sddm-astronaut-theme";
    extraPackages = [
      astronautTheme
      pkgs.kdePackages.qtmultimedia
    ];
  };
  environment.systemPackages = [ astronautTheme ];
}
