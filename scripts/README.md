# Desktop installers

Run these from the NixOS workstation in this repository:

- `./scripts/install-gnome-profile` — existing customized GNOME profile.
- `./scripts/switch-to-gnome` — switch back to GNOME after selecting Plasma or Hyprland.
- `./scripts/install-kde-plasma` — KDE Plasma 6 with SDDM.
- `./scripts/install-ml4w-hyprland` — Hyprland plus the current ML4W dotfiles.

Use `--build` to evaluate and build without switching; the previous desktop selection is restored automatically afterward. The default is `--switch`, which asks for confirmation before activation. `--yes` skips that confirmation. Successful switches are tracked so these installers can safely switch between the managed desktop profiles without requiring a manual Git commit.

The ML4W installer uses the current Hyprland and Quickshell packages from nixpkgs-unstable, clones the upstream repository to `~/.mydotfiles/com.ml4w.dotfiles`, and backs up conflicting entries from `~/.config` before linking ML4W's configuration. It does not execute ML4W's Arch/Fedora/Ubuntu/openSUSE package-manager scripts.
