# Desktop environments

Each directory is one mutually exclusive NixOS desktop profile:

- `gnome/default.nix` — GNOME (currently selected by `hosts/babeh/default.nix`).
- `hyprland/default.nix` — Hyprland compositor and XDG desktop portals.
- `plasma/default.nix` — KDE Plasma 6.

Select exactly one profile in `hosts/babeh/default.nix`. Do not import multiple
profiles together unless intentionally configuring a multi-desktop machine.

Display managers are separate under `modules/display-manager/`:
- `gdm.nix` for GNOME.
- `sddm.nix` for Plasma or Hyprland.

Switch both the desktop profile and display manager together. The current host
continues to use GNOME + GDM; the alternative profiles are prepared but inactive.
