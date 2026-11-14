# Home Manager desktop profiles

User-level desktop configuration is kept separate from host-wide Home Manager
settings:

- `gnome/default.nix` — the customized GNOME profile: WhiteSur-Dark theme and
  libadwaita assets, macOS-style window controls, GTK3/GTK4 styling, KGX
  terminal inset/glass styling, GNOME Shell extensions, Blur my Shell,
  Quick Settings glass styling, wallpaper, dconf preferences, workspaces and
  keyboard shortcuts.
- `hyprland/default.nix` — Hyprland user session enablement; add compositor
  settings, keybindings, Waybar and terminal configuration alongside it.
- `plasma/default.nix` — reserved for Plasma-specific user settings and packages.

The active profile is imported by `home-manager/babeh.nix`. Keep general
applications, shell configuration, MIME defaults and user services in that
root module. Import only the profile matching the selected desktop.
