# Home Manager desktop profiles

- gnome/: customized GNOME, WhiteSur, Blur My Shell and GNOME-specific settings.
- plasma/: KDE Plasma user profile (system services are configured by NixOS).
- hyprland/: ML4W owns its Hyprland configuration under ~/.config; Home Manager avoids generating a competing default config.

Use scripts/install-kde-plasma or scripts/install-ml4w-hyprland to select a system profile. The installers back up host and Home Manager files before changing imports.
