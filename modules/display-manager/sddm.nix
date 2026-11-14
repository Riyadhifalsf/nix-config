# SDDM display manager for KDE Plasma or Hyprland sessions.
{ ... }:
{
  services.xserver.enable = true;
  services.xserver.displayManager.sddm.enable = true;
}
