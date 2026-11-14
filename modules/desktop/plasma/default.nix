# KDE Plasma 6 system profile. Import this instead of another desktop profile.
{ pkgs, ... }:
{
  services.xserver.enable = true;
  services.desktopManager.plasma6.enable = true;

  # WhiteSur's Qt widget theme engine for Qt 5 and Qt 6 applications.
  environment.systemPackages = with pkgs; [
    kdePackages.kconfig
    qt6Packages.qtstyleplugin-kvantum
    libsForQt5.qtstyleplugin-kvantum
  ];

  # Plasma's display manager is configured separately in modules/display-manager/sddm.nix.
}
