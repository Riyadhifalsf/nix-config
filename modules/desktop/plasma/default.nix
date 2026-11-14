# KDE Plasma 6 system profile. Import this instead of another desktop profile.
{ ... }:
{
  services.xserver.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Plasma's display manager is configured separately in modules/display-manager/sddm.nix.
}
