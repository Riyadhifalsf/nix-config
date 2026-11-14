{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    neovim
    wget
    git
    fastfetch
    flatpak
    sassc
    gtk-engine-murrine
    gnome-themes-extra
    papirus-icon-theme
    bibata-cursors
    glib
    mesa
    mesa-demos
    htop
    mono
    iptables
    dnsmasq
    iptables-legacy
  ];

  fonts.packages = with pkgs; [
    (nerdfonts.override { fonts = [ "Meslo" ]; })
  ];

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };
}
