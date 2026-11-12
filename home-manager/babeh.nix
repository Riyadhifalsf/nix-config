{ lib, pkgs, ... }:

let
  blueWallpaper = "file:///etc/wallpaper-blue-night.jpg";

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
    gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
  };

  dconf.settings = {
    "org/gnome/desktop/background" = {
      picture-uri = blueWallpaper;
      picture-uri-dark = blueWallpaper;
      picture-options = "zoom";
    };

    "org/gnome/desktop/peripherals/touchpad" = {
      natural-scroll = false;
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

    # macOS traffic-light controls on the left side of each window.
    "org/gnome/desktop/wm/preferences" = {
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
        "dash-to-dock@micxgx.gmail.com"
      ];
    };

    "org/gnome/shell/extensions/user-theme" = {
      name = "WhiteSur-Dark";
    };

    # A centered, always-visible macOS-style dock.
    "org/gnome/shell/extensions/dash-to-dock" = {
      dock-position = "BOTTOM";
      dock-fixed = true;
      autohide = false;
      intellihide = false;
      intellihide-mode = "FOCUS_APPLICATION_WINDOWS";
      autohide-in-fullscreen = true;
      dash-max-icon-size = 48;
      transparency-mode = "FIXED";
      background-opacity = 0.24;
      running-indicator-style = "DOTS";
      apply-custom-theme = true;
      custom-theme-shrink = true;
      show-trash = true;
      show-mounts = false;
      show-show-apps-button = true;
      show-apps-at-top = false;
      extend-height = false;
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
