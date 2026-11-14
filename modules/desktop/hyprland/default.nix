# NixOS base for the current ML4W Hyprland dotfiles.
{ pkgs, ... }:
{
  programs.hyprland = {
    enable = true;
    package = pkgs.unstable.hyprland;
    portalPackage = pkgs.unstable.xdg-desktop-portal-hyprland;
    xwayland.enable = true;
  };

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.unstable.xdg-desktop-portal-hyprland
      pkgs.xdg-desktop-portal-gtk
    ];
  };

  environment.systemPackages = with pkgs.unstable; [
    quickshell kitty waybar rofi walker matugen awww
    cliphist hypridle hyprlock hyprsunset grim slurp wl-clipboard
    brightnessctl playerctl nwg-look qt6Packages.qt6ct bibata-cursors
    papirus-icon-theme kora-icon-theme font-awesome oh-my-posh imagemagick jq socat
    grimblast hyprshot wlogout swappy
    networkmanagerapplet pavucontrol nautilus
  ];
}
