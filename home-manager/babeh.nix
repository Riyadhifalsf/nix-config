{ lib, pkgs, ... }:

let
  blueWallpaper = "file:///etc/gdm-background.jpg";

  whiteSurTheme = pkgs.whitesur-gtk-theme.override {
    colorVariants = [ "Dark" ];
    iconVariant = "apple";
    panelOpacity = "45";
    panelSize = "default";
  };
in
{
  imports = [
    ../modules/programs/gpg-agent.nix
    ../modules/programs/zsh/zsh.nix
  ];

  home.stateVersion = "24.11";
  home.username = "babeh";
  home.homeDirectory = "/home/babeh";

  # Desktop Commander Quick Settings ON/OFF controller.
  home.file.".local/bin/start-desktop-commander-remote" = {
    source = ../scripts/start-desktop-commander-remote;
    executable = true;
  };

  # Run Desktop Commander as a user service so Quick Settings can reliably
  # start and stop the complete npm/node process tree without duplicates.
  systemd.user.services.desktop-commander = {
    Unit = {
      Description = "Desktop Commander Remote MCP";
      After = [ "network-online.target" ];
    };
    Service = {
      Type = "simple";
      # npm's npx launcher uses /usr/bin/env node, so expose the custom
      # /usr/local Node installation to the systemd user service.
      Environment = "PATH=/usr/local/bin:/run/wrappers/bin:/home/babeh/.nix-profile/bin:/nix/profile/bin:/etc/profiles/per-user/babeh/bin:/run/current-system/sw/bin";
      ExecStart = "/usr/local/bin/npx --yes @wonderwhy-er/desktop-commander@latest remote";
      Restart = "on-failure";
      RestartSec = 3;
    };
  };

  # WhiteSur reproduces the macOS Big Sur / Sonoma look for GTK apps.
  gtk = {
    enable = true;

    theme = {
      name = "WhiteSur-Dark";
      package = whiteSurTheme;
    };

    iconTheme = {
      name = "WhiteSur-dark";
      package = pkgs.whitesur-icon-theme;
    };

    cursorTheme = {
      name = "WhiteSur-cursors";
      package = pkgs.whitesur-cursors;
      size = 24;
    };

    # Restore GNOME's native font metrics to avoid the wider-looking
    # typography introduced by the macOS-inspired font override.
    font = {
      name = "Cantarell";
      size = 11;
    };

    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
    gtk3.extraConfig.gtk-decoration-layout = "close,minimize,maximize:";
    gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
    gtk4.extraConfig.gtk-decoration-layout = "close,minimize,maximize:";
  };

  # Kitty terminal styling: match WhiteSur Dark while retaining GNOME titlebar controls.
  home.file.".config/kitty/kitty.conf".source = ../config/kitty/kitty.conf;

  dconf.settings = {
    "org/gnome/desktop/background" = {
      picture-uri = blueWallpaper;
      picture-uri-dark = blueWallpaper;
      picture-options = "zoom";
    };

    "org/gnome/desktop/peripherals/touchpad" = {
      natural-scroll = true;
    };

    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "WhiteSur-Dark";
      icon-theme = "WhiteSur-dark";
      cursor-theme = "WhiteSur-cursors";
      cursor-size = 24;
      font-name = "Cantarell 11";
      document-font-name = "Cantarell 11";
      monospace-font-name = "Monospace 11";
    };

    # WhiteSur window decorations with macOS traffic-light controls on the left.
    "org/gnome/desktop/wm/preferences" = {
      theme = "WhiteSur-Dark";
      button-layout = "close,minimize,maximize:";
    };

    # Handy Super-key shortcuts, with macOS-inspired conventions.
    "org/gnome/settings-daemon/plugins/media-keys" = {
      custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/browser/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/file-manager/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/settings/"
      ];
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/browser" = {
      name = "Web Browser";
      command = "google-chrome-stable";
      binding = "<Super>b";
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/file-manager" = {
      name = "File Manager";
      command = "nautilus --new-window";
      binding = "<Super>e";
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal" = {
      name = "Terminal";
      command = "kitty";
      binding = "<Super>Return";
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/settings" = {
      name = "System Settings";
      command = "gnome-control-center";
      binding = "<Super>i";
    };

    "org/gnome/settings-daemon/plugins/power" = {
      sleep-inactive-ac-type = "nothing";
      sleep-inactive-ac-timeout = lib.hm.gvariant.mkInt32 0;
      sleep-inactive-battery-type = "nothing";
      sleep-inactive-battery-timeout = lib.hm.gvariant.mkInt32 0;
    };

    "org/gnome/shell" = {
      disable-user-extensions = false;
      enabled-extensions = [
        "user-theme@gnome-shell-extensions.gcampax.github.com"
        "desktop-commander-toggle@babeh"
      ];
    };

    "org/gnome/shell/extensions/user-theme" = {
      name = "WhiteSur-Dark";
    };
  };

  home.packages = with pkgs; [
    # Daily applications
    google-chrome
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

    # Fast, user-friendly terminal utilities.
    eza
    bat
    fd
    ripgrep
    tealdeer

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
    zsh-powerlevel10k
  ];
}
