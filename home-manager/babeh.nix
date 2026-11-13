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

  # Single Quick Settings controller for the existing Desktop Commander remote.
  home.file.".local/bin/start-desktop-commander-remote" = {
    source = ../scripts/start-desktop-commander-remote;
    executable = true;
  };

  # Start a managed instance only when no external Desktop Commander connector
  # is already running; the launcher checks this before starting the service.
  systemd.user.services.desktop-commander = {
    Unit = {
      Description = "Desktop Commander Remote MCP";
      After = [ "network-online.target" ];
    };
    Service = {
      Type = "simple";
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
    gtk3.extraConfig.gtk-decoration-layout = ":minimize,maximize,close";
    gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
    gtk4.extraConfig.gtk-decoration-layout = ":minimize,maximize,close";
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

    # Use GNOME’s default window-control placement on the right.
    "org/gnome/desktop/wm/preferences" = {
      theme = "WhiteSur-Dark";
      button-layout = ":minimize,maximize,close";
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

    # Keep the display awake indefinitely: no idle blanking, dimming, or lock screen.
    "org/gnome/desktop/session" = {
      idle-delay = lib.hm.gvariant.mkUint32 0;
    };

    "org/gnome/desktop/screensaver" = {
      idle-activation-enabled = false;
      lock-enabled = false;
    };

    "org/gnome/settings-daemon/plugins/power" = {
      idle-dim = false;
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
