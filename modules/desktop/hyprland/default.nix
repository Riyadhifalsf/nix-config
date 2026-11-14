# Hyprland system profile. Import this instead of another desktop profile.
{ pkgs, ... }:
{
  programs.hyprland.enable = true;

  # Portals are required for file pickers, screen sharing and desktop integration.
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # Keep the system-level Hyprland module focused on the compositor.
  # User keybindings, appearance and Waybar belong in Home Manager.
}
