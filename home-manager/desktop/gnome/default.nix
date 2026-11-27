{
  lib,
  pkgs,
  ...
}: let
  # Upstream Blur my Shell includes the Popups blur controls for Quick Settings.
  # nixpkgs 24.11 carries an older build without that feature, so package the
  # GNOME 47-compatible upstream revision declaratively.
  blurMyShell = pkgs.stdenvNoCC.mkDerivation {
    pname = "blur-my-shell";
    version = "78-${builtins.substring 0 7 "de65735d3ebdf6c28b97c32db31958321123b550"}";
    src = pkgs.fetchFromGitHub {
      owner = "aunetx";
      repo = "blur-my-shell";
      rev = "de65735d3ebdf6c28b97c32db31958321123b550";
      hash = "sha256-mTDE8YSZVbE7Q7zqlIAXEtdELZVjbX9XA1n07cgDBxc=";
    };
    nativeBuildInputs = [pkgs.glib pkgs.gnome-shell pkgs.gnumake pkgs.gettext pkgs.unzip];
    buildPhase = ''
      runHook preBuild
      make build
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/share/gnome-shell/extensions/blur-my-shell@aunetx"
      ${pkgs.unzip}/bin/unzip -q build/blur-my-shell@aunetx.shell-extension.zip -d "$out/share/gnome-shell/extensions/blur-my-shell@aunetx"
      glib-compile-schemas "$out/share/gnome-shell/extensions/blur-my-shell@aunetx/schemas"
      runHook postInstall
    '';
  };

  menusPanel = pkgs.stdenvNoCC.mkDerivation {
    pname = "menus-panel";
    version = "1";
    src = ./extensions;
    installPhase = ''
      mkdir -p "$out/share/gnome-shell/extensions/menus-panel@babeh"
      cp -r "$src/menus-panel@babeh"/. "$out/share/gnome-shell/extensions/menus-panel@babeh/"
    '';
  };

  appMenu = pkgs.stdenvNoCC.mkDerivation {
    pname = "appmenu-gnome-extension";
    version = "5.7.1";
    src = pkgs.fetchFromGitHub {
      owner = "ChathurangaBW";
      repo = "AppMenu";
      rev = "1598756abaedde9991ac90883b26960390207e6b";
      hash = "sha256-v7Stx4UZJCzvHL2qpjzhoEbmotTtRXFn7ZkbU6B0da8=";
    };
    nativeBuildInputs = [pkgs.glib];
    installPhase = ''
      runHook preInstall
      extensionDir="$out/share/gnome-shell/extensions/appmenu@ChathurangaBW.github.io"
      mkdir -p "$extensionDir"
      cp -r "$src"/. "$extensionDir/"
      chmod -R u+w "$extensionDir"
      glib-compile-schemas "$extensionDir/schemas"
      runHook postInstall
    '';
  };

  blueWallpaper = "file:///etc/gdm-background.jpg";

  menusAppearance = {
    gtkTheme = "WhiteSur-Dark";
    iconTheme = "WhiteSur-dark";
    cursorTheme = "Bibata-Modern-Ice";
    glass = true;
  };

  # Extend WhiteSur's actual GNOME Shell stylesheet (not GTK CSS) so the
  # Quick Settings popup and its nested controls get a consistent glass look.
  whiteSurTheme = pkgs.callPackage ../../../packages/themes/whitesur-gtk.nix {};
in {
  # WhiteSur reproduces the macOS Big Sur / Sonoma look for GTK apps.
  gtk = {
    enable = true;

    theme = {
      name = menusAppearance.gtkTheme;
      package = whiteSurTheme;
    };

    iconTheme = {
      name = "WhiteSur-dark";
      package = pkgs.whitesur-icon-theme;
    };

    cursorTheme = {
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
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

    # Terminal content inset is independent of window decoration styling.
    gtk4.extraCss = ''
      /* Explicit standalone WhiteSur libadwaita stylesheet and relative assets. */
      @import url("file://${whiteSurTheme}/share/themes/WhiteSur-Dark/libadwaita/gtk.css");

      /* GNOME Console terminal glass: GTK-supported declarations only. */
      vte-terminal,
      vte-terminal.terminal {
        padding-top: 20px;
        padding-bottom: 20px;
        padding-left: 28px;
        padding-right: 28px;
        /* Stronger KGX glass: let the shell blur show through without losing text contrast. */
        background-color: rgba(18, 25, 38, 0.28);
        background-clip: padding-box;
      }
    '';
  };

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
      gtk-theme = menusAppearance.gtkTheme;
      icon-theme = menusAppearance.iconTheme;
      cursor-theme = menusAppearance.cursorTheme;
      cursor-size = 24;
      font-name = "Cantarell 11";
      document-font-name = "Cantarell 11";
      monospace-font-name = "Monospace 11";
    };

    # Keep only three workspaces available at startup. Extra workspaces are
    # appended on demand by the lazy-workspaces GNOME Shell extension.
    "org/gnome/mutter" = {
      dynamic-workspaces = false;
    };

    "org/gnome/desktop/wm/preferences" = {
      theme = menusAppearance.gtkTheme;
      button-layout = "close,minimize,maximize:";
      num-workspaces = 3;
      workspace-names = [
        "Workspace 1"
        "Workspace 2"
        "Workspace 3"
      ];
    };

    # GNOME Shell's dock also binds Super+1..9 to application switching.
    # Clear those competing bindings so the WM workspace bindings win.
    "org/gnome/shell/keybindings" = {
      "switch-to-application-1" = [];
      "switch-to-application-2" = [];
      "switch-to-application-3" = [];
      "switch-to-application-4" = [];
      "switch-to-application-5" = [];
      "switch-to-application-6" = [];
      "switch-to-application-7" = [];
      "switch-to-application-8" = [];
      "switch-to-application-9" = [];
    };

    # Keyboard shortcuts for window management, app switching, and workspaces.
    "org/gnome/desktop/wm/keybindings" = {
      close = ["<Super>q"];
      minimize = ["<Super>h"];
      maximize = ["<Super>Up"];
      unmaximize = ["<Super>Down"];
      show-desktop = ["<Super>d"];
      switch-applications = ["<Super>Tab"];
      switch-applications-backward = ["<Shift><Super>Tab"];
      switch-windows = ["<Super>grave"];
      switch-windows-backward = ["<Shift><Super>grave"];
      switch-to-workspace-left = ["<Super>Page_Up"];
      switch-to-workspace-right = ["<Super>Page_Down"];
      move-to-workspace-left = ["<Super><Shift>Page_Up"];
      move-to-workspace-right = ["<Super><Shift>Page_Down"];
      "switch-to-workspace-1" = ["<Super>1"];
      "switch-to-workspace-2" = ["<Super>2"];
      "switch-to-workspace-3" = ["<Super>3"];
      "move-to-workspace-1" = ["<Super><Shift>1"];
      "move-to-workspace-2" = ["<Super><Shift>2"];
      "move-to-workspace-3" = ["<Super><Shift>3"];
      "move-to-workspace-4" = [];
      "move-to-workspace-5" = [];
      "move-to-workspace-6" = [];
      "move-to-workspace-7" = [];
      "move-to-workspace-8" = [];
      "move-to-workspace-9" = [];
      "move-to-workspace-10" = [];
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
      command = "firefox";
      binding = "<Super>b";
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/file-manager" = {
      name = "File Manager";
      command = "nautilus --new-window";
      binding = "<Super>e";
    };

    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal" = {
      name = "Terminal";
      command = "kgx";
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
        "youtube-ambient@babeh"
        "appmenu@ChathurangaBW.github.io"
        "lazy-workspaces@babeh"
        "blur-my-shell@aunetx"
        "dash-to-dock@micxgx.gmail.com"
      ];
    };

    "org/gnome/shell/extensions/user-theme" = {
      name = "WhiteSur-Dark";
    };

    # macOS-style global application menu in the GNOME top panel.
    "org/gnome/shell/extensions/dash-to-dock" = {
      dock-fixed = true;
      autohide = false;
      autohide-in-fullscreen = true;
      intellihide = false;
      dock-position = "BOTTOM";
      extend-height = false;
    };

    "org/gnome/shell/extensions/appmenu" = {
      # Restore the NixOS distribution mark in the global menu bar.
      menu-icon = "NixOS";
      lock-to-focused-app = true;
      show-os-icon = true;
      show-user-switcher = false;
      show-workspace-indicator = false;
      use-real-menus = true;
    };

    # Subtle frosted-glass effect for application windows. Keep the window
    # content readable while allowing a little of the background to show.
    # Dynamic frosted-glass blur for GNOME Quick Settings and its submenus.
    "org/gnome/shell/extensions/blur-my-shell/popup" = {
      blur = menusAppearance.glass;
      static-blur = false;
      blur-quick-settings = true;
      blur-submenus = true;
      quick-settings-corner-radius = 26;
      submenu-corner-radius = 22;
      style-popup = 2;
    };

    "org/gnome/shell/extensions/blur-my-shell/panel".blur = menusAppearance.glass;
    "org/gnome/shell/extensions/blur-my-shell/overview".blur = menusAppearance.glass;
    "org/gnome/shell/extensions/blur-my-shell/dash-to-dock".blur = menusAppearance.glass;
    "org/gnome/shell/extensions/blur-my-shell/lockscreen".blur = menusAppearance.glass;
    "org/gnome/shell/extensions/blur-my-shell/appfolder".blur = menusAppearance.glass;
    "org/gnome/shell/extensions/blur-my-shell/window-list".blur = menusAppearance.glass;
    "org/gnome/shell/extensions/blur-my-shell/coverflow-alt-tab".blur = menusAppearance.glass;
    "org/gnome/shell/extensions/blur-my-shell/screenshot".blur = menusAppearance.glass;

    # Apply a restrained frosted-glass blur to all application windows.
    "org/gnome/shell/extensions/blur-my-shell/applications" = {
      blur = menusAppearance.glass;
      static-blur = false;
      enable-all = true;
      # Strong frosted-glass effect across application windows.
      sigma = 60;
      opacity = 145;
      dynamic-opacity = false;
      pipeline = "pipeline_default";
      corner-radius = 12;
      corner-when-maximized = false;
      unblur-when-fullscreen = true;
      blur-menus = true;
    };
  };

  # Packages used only by the logged-in GNOME desktop session.
  home.file.".local/share/gnome-shell/extensions/appmenu@ChathurangaBW.github.io" = {
    source = "${appMenu}/share/gnome-shell/extensions/appmenu@ChathurangaBW.github.io";
    recursive = true;
  };

  home.file.".local/share/gnome-shell/extensions/youtube-ambient@babeh" = {
    source = ../../../extensions/youtube-ambient;
    recursive = true;
  };

  systemd.user.services.youtube-ambient-bridge = {
    Unit = {
      Description = "Local YouTube Ambient Desktop color receiver";
      After = ["graphical-session.target"];
    };
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.python3}/bin/python3 %h/nix-config/tools/youtube-ambient/server.py";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install.WantedBy = ["default.target"];
  };

  home.packages = [
    blurMyShell
    menusPanel
    pkgs.papirus-icon-theme
    pkgs.gtk-engine-murrine
    pkgs.gnome-themes-extra
    pkgs.gnomeExtensions.user-themes
    pkgs.gnomeExtensions.dash-to-dock
  ];
}
