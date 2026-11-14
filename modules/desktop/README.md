# Desktop profiles

Import exactly one desktop profile in hosts/babeh/default.nix.

- gnome/: GNOME with GDM.
- plasma/: KDE Plasma 6; pair with modules/display-manager/sddm.nix.
- hyprland/: Hyprland and ML4W runtime dependencies from nixpkgs-unstable; pair with SDDM.

The ML4W project documents Arch, Fedora, Ubuntu/apt and openSUSE installation flows, not NixOS. This repository integrates its dotfiles with NixOS and does not run the upstream distro package installer.
