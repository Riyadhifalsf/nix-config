# NixOS desktop installers

Each installer selects one desktop-specific NixOS module, matching Home Manager profile, and display manager. The installers do not enable all desktop environments simultaneously.

## Desktop profiles

- `./scripts/install-gnome-profile` — GNOME + GDM.
- `./scripts/install-kde-plasma` — KDE Plasma 6 + SDDM + WhiteSur KDE base theme.
- `./scripts/install-ml4w-hyprland` — Hyprland + SDDM + optional ML4W dotfiles.
- `./scripts/install-xfce` — XFCE + LightDM.
- `./scripts/install-cinnamon` — Cinnamon + LightDM.
- `./scripts/install-mate` — MATE + LightDM.
- `./scripts/install-budgie` — Budgie + LightDM.
- `./scripts/install-lxde` — lightweight LXDE session composed from LXSession, LXPanel, PCManFM and Openbox. NixOS 24.11 has no first-party LXDE desktopManager module.
- `./scripts/install-lxqt` — LXQt + LightDM.

Use `--build` to build without activation; `--switch` activates after confirmation; `--yes` skips confirmation. The profile selector backs up the current host and Home Manager configuration and tracks successful switches. Only one managed desktop profile is selected at a time.

## Five modern GTK themes

Run `./scripts/install-modern-theme all` to install all five, or choose one:

| Theme | Style |
|---|---|
| `whitesur` | macOS-inspired |
| `colloid` | Material / rounded |
| `fluent` | Windows 11-inspired |
| `orchis` | Material Design |
| `graphite` | minimal / dark |

Example: `./scripts/install-modern-theme colloid` installs and applies Colloid. Use `./scripts/install-modern-theme colloid --apply` to reapply an already-installed theme. These GTK theme families are shared by GNOME, XFCE, Cinnamon, MATE, Budgie, LXDE, and GTK applications under Hyprland. The installer writes GTK 3/4 preferences, GSettings, and XFCE settings when those tools are available.

## Five KDE Plasma themes

Run one of these inside a Plasma session:

- `./scripts/install-kde-theme whitesur`
- `./scripts/install-kde-theme catppuccin`
- `./scripts/install-kde-theme orchis`
- `./scripts/install-kde-theme layan`
- `./scripts/install-kde-theme fluent`

Plasma themes are installed in user-level directories. When KDE exposes a matching Global Theme ID, the installer applies it; otherwise it leaves the assets installed and explains where to select the theme in System Settings.

For LXQt's native Qt widgets, use the matching Kvantum installer:

- `./scripts/install-lxqt-theme whitesur`
- `./scripts/install-lxqt-theme colloid`
- `./scripts/install-lxqt-theme fluent`
- `./scripts/install-lxqt-theme orchis`
- `./scripts/install-lxqt-theme layan`

## Notes

- LXDE is a legacy session assembled from upstream components because the pinned NixOS 24.11 release does not expose a native LXDE desktopManager option. LXQt is the maintained Qt alternative.
- GTK themes do not automatically theme every Qt/KDE widget. Plasma and LXQt have separate native Qt/Kvantum installers.
- The theme scripts clone upstream projects to `~/.local/src`; review upstream licenses and project changes before installing.
- Keep the current GNOME profile available until another profile has built and booted successfully.

## Unified installer

Use the single entry point from the repository root:

- `./install.sh` — interactive menu for every desktop and theme installer.
- `./install.sh desktop xfce --build` — test a desktop profile without switching.
- `./install.sh gtk all` — install all five GTK themes.
- `./install.sh gtk colloid --apply` — apply an installed GTK theme.
- `./install.sh plasma-theme whitesur` — install a Plasma theme.
- `./install.sh lxqt-theme fluent` — install an LXQt/Kvantum theme.

The unified script delegates to the existing dedicated installers, so their profile backups, confirmation prompts, and activation checks remain in effect.
