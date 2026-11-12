{ lib, pkgs, ... }:

let
  blueWallpaper = "file:///etc/wallpaper-blue-night.jpg";
in
{
  imports = [
    ../modules/programs/gpg-agent.nix
    ../modules/programs/zsh/zsh.nix
  ];

  home.stateVersion = "24.11";
  home.username = "babeh";
  home.homeDirectory = "/home/babeh";

  # GNOME desktop defaults.
  dconf.settings = {
    "org/gnome/desktop/background" = {
      picture-uri = blueWallpaper;
      picture-uri-dark = blueWallpaper;
      picture-options = "zoom";
    };

    "org/gnome/desktop/peripherals/touchpad" = {
      natural-scroll = false;
    };

    # Never suspend on inactivity, on AC power or battery.
    "org/gnome/settings-daemon/plugins/power" = {
      sleep-inactive-ac-type = "nothing";
      sleep-inactive-ac-timeout = lib.hm.gvariant.mkInt32 0;
      sleep-inactive-battery-type = "nothing";
      sleep-inactive-battery-timeout = lib.hm.gvariant.mkInt32 0;
    };
  };

  home.packages = with pkgs; [
    # Daily applications
    keepassxc
    bitwarden-desktop
    vscode
    spotify
    obsidian
    telegram-desktop
    wpsoffice
    neovim
    arduino-ide
    planify
    codeblocksFull
    distrobox
    tree
    lutris
    wine
    unrar
    kitty

    # Python
    python3
    python3Packages.pip
    python3Packages.pytest
    python3Packages.python-lsp-server

    # Go
    go
    gopls

    # Rust
    rustc
    cargo
    rust-analyzer

    # C / C++
    gcc
    llvmPackages_18.clang-unwrapped
    gnumake
    cmake
    ninja
    gdb
    lldb
    pkg-config

    # Nix development
    nil
    nixd
    alejandra

    # General development utilities and databases
    direnv
    just
    jq
    sqlite
    postgresql_16

    # Zsh
    zsh
    zsh-autosuggestions
    zsh-syntax-highlighting
    zsh-powerlevel10k
  ];
}
