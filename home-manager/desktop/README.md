# Home Manager desktop profiles

User-level desktop configuration is kept separate from NixOS system modules:

- `gnome/default.nix` — GNOME profile (the existing detailed GNOME setup remains
  in `home-manager/babeh.nix` for now to avoid disturbing its theme/extensions).
- `hyprland/default.nix` — Hyprland user session enablement; add compositor
  settings, keybindings, Waybar and terminal configuration alongside it.
- `plasma/default.nix` — reserved for Plasma-specific user settings and packages.

Import the matching profile from `home-manager/babeh.nix` only when selecting
that desktop. The alternative profiles are not imported by the current host.
