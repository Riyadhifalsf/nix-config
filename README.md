# NixOS GNOME Workstation

Declarative NixOS configuration for the `babeh` host, using GNOME, GDM, and Home Manager.

## Features

- GNOME desktop with GDM and a WhiteSur macOS-inspired dark theme.
- WhiteSur icons and macOS-style pointer/cursor.
- Apple-style shell theme, bottom dock, and left-side window controls.
- Traditional touchpad scrolling (natural scrolling disabled).
- Automatic suspend and hibernation disabled system-wide.
- GNOME power management set to never sleep on inactivity, on AC power and battery.
- Blue night-sky wallpaper shared by the GNOME session and GDM greeter.
- Home Manager-managed desktop applications and programming tools.
- Core services, networking, printing, audio, Bluetooth, and virtualization settings.

## Layout

- `flake.nix`: NixOS and Home Manager flake entry point.
- `hosts/babeh/`: host-specific configuration and hardware settings.
- `modules/core/`: boot, power, users, locale, networking, and system packages.
- `modules/desktop/gnome/`: GNOME desktop configuration and theme assets.
- `modules/display-manager/`: GDM configuration.
- `modules/services/`: system services.
- `modules/programs/`: application and shell modules.
- `home-manager/`: user applications, GNOME preferences, and development tools.

## Rebuild

From this repository:

```sh
sudo nixos-rebuild switch --flake .#babeh
```

The wallpaper is stored at `home-manager/config/assets/wallpaper-blue-night.jpg` and installed at `/etc/wallpaper-blue-night.jpg` for both GDM and the user session.
