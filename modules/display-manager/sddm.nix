# SDDM display manager for KDE Plasma or Hyprland sessions.
{ ... }:
{
  services.xserver.enable = true;
  services.displayManager.sddm.enable = true;
}
