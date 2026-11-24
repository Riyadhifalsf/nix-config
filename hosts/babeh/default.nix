{ config, pkgs, ... }:

{
  imports = [
    # Hardware and core system
    ./hardware-configuration.nix
    ../../modules/core/bootloader.nix
    ../../modules/core/users.nix
    ../../modules/core/packages.nix
    ../../modules/core/locale.nix
    ../../modules/core/kernel-settings.nix
    ../../modules/core/network.nix
    ../../modules/core/power.nix
    ../../modules/core/nixpkgs.nix
    ../../modules/core/bluetooth.nix

    # Services
    ../../modules/services/printing.nix
    ../../modules/services/flatpak.nix
    ../../modules/services/tor.nix
    ../../modules/services/keymap.nix
    ../../modules/services/pipewire.nix
    ../../modules/services/samba-config.nix

    # KDE Plasma 6 desktop and SDDM Astronaut login theme
    ../../modules/desktop/plasma
    ../../modules/display-manager/sddm.nix

    # Programs
    ../../modules/programs/firefox.nix
    ../../modules/programs/steam.nix
    ../../modules/programs/virt-manager.nix
    ../../modules/programs/adb.nix
  ];

  # Home Manager is managed together with the NixOS generation.
  home-manager = {
    # Preserve pre-existing GTK config files before Home Manager replaces them.
    backupFileExtension = "backup";
    useGlobalPkgs = true;
    useUserPackages = true;
    users.babeh = import ../../home-manager/babeh.nix;
  };

  programs.dconf.enable = true;

  boot.kernel.sysctl = {
    "kernel.unprivileged_userns_clone" = 1;
  };

  system.stateVersion = "24.11";
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
}
