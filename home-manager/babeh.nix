{ lib, pkgs, ... }:

let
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
    nativeBuildInputs = [ pkgs.glib pkgs.gnome-shell pkgs.gnumake pkgs.gettext pkgs.unzip ];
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

  blueWallpaper = "file:///etc/gdm-background.jpg";

  # Extend WhiteSur's actual GNOME Shell stylesheet (not GTK CSS) so the
  # Quick Settings popup and its nested controls get a consistent glass look.
  whiteSurTheme = (pkgs.whitesur-gtk-theme.override {
    colorVariants = [ "Dark" ];
    iconVariant = "gnome";
    panelOpacity = "45";
    panelSize = "default";
  }).overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      # WhiteSur GTK3/GTK4 title buttons are PNGs embedded into gtk.gresource.
      # Recolor only the close-button palette; leave image dimensions, indexes,
      # alpha/transparency, and the yellow/green assets untouched.
      ${pkgs.python3}/bin/python3 - <<'PYPNG'
import struct
import zlib
from pathlib import Path

asset_dir = Path("src/assets/gtk/windows-assets/titlebutton")
files = sorted(asset_dir.glob("titlebutton-close*.png"))
if not files:
    raise SystemExit(f"No WhiteSur close-button PNG assets found in {asset_dir}")

signature = b"\x89PNG\r\n\x1a\n"
patched = 0
for path in files:
    raw = path.read_bytes()
    if not raw.startswith(signature):
        raise SystemExit(f"Not a PNG: {path}")
    out = bytearray(signature)
    offset = len(signature)
    palette_found = False
    while offset < len(raw):
        length = struct.unpack(">I", raw[offset:offset + 4])[0]
        kind = raw[offset + 4:offset + 8]
        payload = raw[offset + 8:offset + 8 + length]
        if kind == b"PLTE":
            if length == 0 or length % 3:
                raise SystemExit(f"Invalid PNG palette: {path}")
            # Near-black graphite so the dot remains discernible on dark chrome.
            payload = bytes((28, 29, 31)) * (length // 3)
            palette_found = True
        crc = zlib.crc32(kind + payload) & 0xffffffff
        out.extend(struct.pack(">I", len(payload)))
        out.extend(kind)
        out.extend(payload)
        out.extend(struct.pack(">I", crc))
        offset += length + 12
    if not palette_found:
        raise SystemExit(f"No indexed-color palette found: {path}")
    path.write_bytes(out)
    patched += 1

print(f"Recolored {patched} WhiteSur close-button PNG states to black; geometry and alpha preserved.")
if patched < 3:
    raise SystemExit("Unexpectedly few close-button states were patched.")
PYPNG
    '';
    postInstall = (old.postInstall or "") + ''
      shell_css="$out/share/themes/WhiteSur-Dark/gnome-shell/gnome-shell.css"
      if [ -f "$shell_css" ]; then
        cat >> "$shell_css" <<'CSS'

/* Babeh glass Quick Settings: translucent surfaces, blur, and neutral white states. */
.quick-settings {
  background-color: rgba(18, 25, 38, 0.42) !important;
  background-image: none !important;
  -st-background-effect: blur;
  border: 1px solid rgba(255, 255, 255, 0.62) !important;
  border-radius: 26px !important;
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.22), 0 12px 36px rgba(0, 0, 0, 0.28) !important;
}

.quick-settings .quick-toggle,
.quick-settings .quick-menu-toggle .quick-toggle,
.quick-settings .quick-settings-system-item .icon-button,
.quick-settings .quick-settings-system-item .button,
.quick-settings .quick-slider .slider-bin {
  background-color: rgba(255, 255, 255, 0.075) !important;
  background-image: none !important;
  -st-background-effect: blur;
  border: 1px solid rgba(255, 255, 255, 0.22) !important;
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.12);
}

.quick-settings .quick-toggle:hover,
.quick-settings .quick-settings-system-item .icon-button:hover {
  background-color: rgba(255, 255, 255, 0.16) !important;
  border-color: rgba(255, 255, 255, 0.55) !important;
}

.quick-settings .quick-toggle:checked,
.quick-settings .quick-toggle:checked:hover,
.quick-settings .quick-toggle:checked:active {
  color: #ffffff !important;
  background-color: rgba(255, 255, 255, 0.23) !important;
  background-image: none !important;
  border: 1px solid rgba(255, 255, 255, 0.78) !important;
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.28), 0 3px 12px rgba(0, 0, 0, 0.16) !important;
}

.quick-settings .quick-toggle-menu {
  background-color: rgba(18, 25, 38, 0.48) !important;
  background-image: none !important;
  -st-background-effect: blur;
  border: 1px solid rgba(255, 255, 255, 0.58) !important;
  border-radius: 22px !important;
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.20), 0 10px 28px rgba(0, 0, 0, 0.24) !important;
}

.quick-settings .quick-toggle-menu .popup-menu-item:hover,
.quick-settings .quick-toggle-menu .popup-menu-item:focus,
.quick-settings .quick-toggle-menu .popup-menu-item.selected {
  color: #ffffff !important;
  background-color: rgba(255, 255, 255, 0.16) !important;
}

.quick-settings .quick-toggle-menu .header .icon.active {
  color: #ffffff !important;
  background-color: rgba(255, 255, 255, 0.22) !important;
  border: 1px solid rgba(255, 255, 255, 0.48);
}

.quick-settings .quick-slider .slider-bin {
  background-color: rgba(255, 255, 255, 0.12) !important;
  border: 1px solid rgba(255, 255, 255, 0.28) !important;
}

/* Strong frosted-glass backdrop: keep the panel highly transparent so the
   Shell blur remains clearly visible instead of being covered by a dark fill. */
.quick-settings {
  background-color: rgba(18, 25, 38, 0.10) !important;
  background-image: none !important;
  -st-background-effect: blur;
  border-color: rgba(255, 255, 255, 0.32) !important;
}

.quick-settings .quick-toggle,
.quick-settings .quick-menu-toggle .quick-toggle,
.quick-settings .quick-settings-system-item .icon-button,
.quick-settings .quick-settings-system-item .button,
.quick-settings .quick-slider .slider-bin {
  background-color: rgba(255, 255, 255, 0.045) !important;
  background-image: none !important;
  -st-background-effect: blur;
}

/* Luminous glass finish: soft white bloom around the panel and controls. */
.quick-settings {
  border-color: rgba(255, 255, 255, 0.38) !important;
  box-shadow:
    inset 0 1px 1px rgba(255, 255, 255, 0.16),
    0 0 7px rgba(255, 255, 255, 0.07),
    0 0 16px rgba(255, 255, 255, 0.045),
    0 12px 30px rgba(0, 0, 0, 0.24) !important;
}

.quick-settings .quick-toggle,
.quick-settings .quick-settings-system-item .icon-button,
.quick-settings .quick-slider .slider-bin {
  transition-duration: 180ms;
  box-shadow:
    inset 0 1px 1px rgba(255, 255, 255, 0.10),
    0 0 4px rgba(255, 255, 255, 0.045) !important;
}

.quick-settings .quick-toggle:hover,
.quick-settings .quick-settings-system-item .icon-button:hover {
  border-color: rgba(255, 255, 255, 0.48) !important;
  background-color: rgba(255, 255, 255, 0.10) !important;
  box-shadow:
    inset 0 1px 2px rgba(255, 255, 255, 0.16),
    0 0 6px rgba(255, 255, 255, 0.10) !important;
}

.quick-settings .quick-toggle:checked,
.quick-settings .quick-toggle:checked:hover,
.quick-settings .quick-toggle:checked:active {
  border-color: rgba(255, 255, 255, 0.58) !important;
  background-color: rgba(255, 255, 255, 0.16) !important;
  box-shadow:
    inset 0 1px 2px rgba(255, 255, 255, 0.20),
    0 0 7px rgba(255, 255, 255, 0.12),
    0 0 14px rgba(255, 255, 255, 0.06) !important;
}

.quick-settings .quick-toggle-menu {
  border-color: rgba(255, 255, 255, 0.36) !important;
  box-shadow:
    inset 0 1px 1px rgba(255, 255, 255, 0.14),
    0 0 7px rgba(255, 255, 255, 0.07),
    0 0 16px rgba(255, 255, 255, 0.045),
    0 10px 26px rgba(0, 0, 0, 0.22) !important;
}

/* Slightly floating glass panel with outward-rounded lower ends. */
#panel {
  margin: 0 8px !important;
  border-radius: 12px !important;
  background-color: rgba(18, 25, 38, 0.44) !important;
  background-image: none !important;
  -st-background-effect: blur;
  border: 0 !important;
  box-shadow:
    0 0 12px rgba(255, 255, 255, 0.14),
    0 8px 26px rgba(0, 0, 0, 0.20) !important;
}

#panel .panel-button {
  border-radius: 18px !important;
  transition-duration: 180ms;
}

#panel .panel-button:hover,
#panel .panel-button:active,
#panel .panel-button:focus {
  background-color: rgba(255, 255, 255, 0.14) !important;
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.22), 0 0 8px rgba(255, 255, 255, 0.16) !important;
}

/* Quick Center split-toggle arrows: match the frosted glass controls.
   Keep GNOME's native dimensions and rounded outer edge unchanged. */
.quick-settings .quick-menu-toggle .quick-toggle-arrow {
  color: rgba(255, 255, 255, 0.92) !important;
  background-color: rgba(220, 235, 255, 0.085) !important;
  background-image: none !important;
  -st-background-effect: blur;
  border: 1px solid rgba(255, 255, 255, 0.24) !important;
  border-left-color: rgba(255, 255, 255, 0.18) !important;
  box-shadow:
    inset 0 1px 1px rgba(255, 255, 255, 0.15),
    0 0 5px rgba(210, 230, 255, 0.055) !important;
  transition-duration: 180ms;
}

.quick-settings .quick-menu-toggle .quick-toggle-arrow:hover,
.quick-settings .quick-menu-toggle .quick-toggle-arrow:focus {
  color: #ffffff !important;
  background-color: rgba(225, 240, 255, 0.16) !important;
  border-color: rgba(255, 255, 255, 0.42) !important;
  box-shadow:
    inset 0 1px 2px rgba(255, 255, 255, 0.20),
    0 0 8px rgba(210, 230, 255, 0.12) !important;
}

.quick-settings .quick-menu-toggle .quick-toggle-arrow:active,
.quick-settings .quick-menu-toggle .quick-toggle-arrow:checked {
  color: #ffffff !important;
  background-color: rgba(225, 240, 255, 0.20) !important;
  border-color: rgba(255, 255, 255, 0.48) !important;
  box-shadow:
    inset 0 1px 3px rgba(255, 255, 255, 0.20),
    0 0 7px rgba(210, 230, 255, 0.10) !important;
}
/* Stronger frosted-glass treatment for every Quick Settings control. */
.quick-settings .quick-toggle,
.quick-settings .quick-menu-toggle,
.quick-settings .quick-menu-toggle .quick-toggle,
.quick-settings .quick-menu-toggle .quick-toggle-arrow,
.quick-settings .quick-settings-system-item .icon-button,
.quick-settings .quick-settings-system-item .button,
.quick-settings .quick-slider .slider-bin,
.quick-settings .quick-slider .slider-bin .slider {
  background-color: rgba(210, 228, 255, 0.14) !important;
  background-image: none !important;
  -st-background-effect: blur;
  border: 1px solid rgba(255, 255, 255, 0.34) !important;
  box-shadow:
    inset 0 1px 1px rgba(255, 255, 255, 0.22),
    inset 0 -1px 1px rgba(10, 18, 32, 0.10),
    0 0 9px rgba(220, 238, 255, 0.09) !important;
  transition-duration: 180ms;
}

.quick-settings .quick-toggle:hover,
.quick-settings .quick-menu-toggle:hover .quick-toggle-arrow,
.quick-settings .quick-settings-system-item .icon-button:hover,
.quick-settings .quick-settings-system-item .button:hover {
  background-color: rgba(225, 240, 255, 0.23) !important;
  border-color: rgba(255, 255, 255, 0.58) !important;
  box-shadow:
    inset 0 1px 2px rgba(255, 255, 255, 0.28),
    0 0 12px rgba(220, 238, 255, 0.15) !important;
}

.quick-settings .quick-toggle:checked,
.quick-settings .quick-toggle:checked:hover,
.quick-settings .quick-toggle:checked:active {
  background-color: rgba(235, 245, 255, 0.27) !important;
  border-color: rgba(255, 255, 255, 0.66) !important;
  box-shadow:
    inset 0 1px 2px rgba(255, 255, 255, 0.32),
    0 0 12px rgba(220, 238, 255, 0.17) !important;
}

.quick-settings .quick-toggle-menu,
.quick-settings .quick-toggle-menu .popup-menu-item {
  -st-background-effect: blur;
}

CSS
        mkdir -p "$out/share/themes/WhiteSur-Dark/gnome-shell/assets"
        cat > "$out/share/themes/WhiteSur-Dark/gnome-shell/assets/activities.svg" <<'NIXLOGO'
<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" viewBox="0 0 48 48">
  <g fill="none" stroke="#ffffff" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round">
    <path d="M24 5v38 M7.55 14.5l32.9 19 M7.55 33.5l32.9-19"/>
    <path d="M24 5l-4 5m4-5 4 5 M24 43l-4-5m4 5 4-5"/>
    <path d="M7.55 14.5l6.5.5m-6.5-.5 2.5 6 M40.45 33.5l-6.5-.5m6.5.5-2.5-6"/>
    <path d="M7.55 33.5l2.5-6m-2.5 6 6.5-.5 M40.45 14.5l-2.5 6m2.5-6-6.5.5"/>
  </g>
</svg>
NIXLOGO
      fi

    '';
  });
in
{
  imports = [
    ../modules/programs/gpg-agent.nix
    ../modules/programs/zsh/zsh.nix
  ];

  home.stateVersion = "24.11";

  # Make Firefox the default browser for web links and HTML documents.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = [ "firefox.desktop" ];
      "application/xhtml+xml" = [ "firefox.desktop" ];
      "application/xml" = [ "firefox.desktop" ];
      "x-scheme-handler/http" = [ "firefox.desktop" ];
      "x-scheme-handler/https" = [ "firefox.desktop" ];
    };
  };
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
      vte-terminal,
      vte-terminal.terminal {
        padding: 20px 28px !important;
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
      gtk-theme = "WhiteSur-Dark";
      icon-theme = "WhiteSur-dark";
      cursor-theme = "Bibata-Modern-Ice";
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
      theme = "WhiteSur-Dark";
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
      "switch-to-application-1" = [ ];
      "switch-to-application-2" = [ ];
      "switch-to-application-3" = [ ];
      "switch-to-application-4" = [ ];
      "switch-to-application-5" = [ ];
      "switch-to-application-6" = [ ];
      "switch-to-application-7" = [ ];
      "switch-to-application-8" = [ ];
      "switch-to-application-9" = [ ];
    };

    # Keyboard shortcuts for window management, app switching, and workspaces.
    "org/gnome/desktop/wm/keybindings" = {
      close = [ "<Super>q" ];
      minimize = [ "<Super>h" ];
      maximize = [ "<Super>Up" ];
      unmaximize = [ "<Super>Down" ];
      show-desktop = [ "<Super>d" ];
      switch-applications = [ "<Super>Tab" ];
      switch-applications-backward = [ "<Shift><Super>Tab" ];
      switch-windows = [ "<Super>grave" ];
      switch-windows-backward = [ "<Shift><Super>grave" ];
      switch-to-workspace-left = [ "<Super>Page_Up" ];
      switch-to-workspace-right = [ "<Super>Page_Down" ];
      move-to-workspace-left = [ "<Super><Shift>Page_Up" ];
      move-to-workspace-right = [ "<Super><Shift>Page_Down" ];
      "switch-to-workspace-1" = [ "<Super>1" ];
      "switch-to-workspace-2" = [ "<Super>2" ];
      "switch-to-workspace-3" = [ "<Super>3" ];
      "move-to-workspace-1" = [ "<Super><Shift>1" ];
      "move-to-workspace-2" = [ "<Super><Shift>2" ];
      "move-to-workspace-3" = [ "<Super><Shift>3" ];
      "move-to-workspace-4" = [ ];
      "move-to-workspace-5" = [ ];
      "move-to-workspace-6" = [ ];
      "move-to-workspace-7" = [ ];
      "move-to-workspace-8" = [ ];
      "move-to-workspace-9" = [ ];
      "move-to-workspace-10" = [ ];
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
        "lazy-workspaces@babeh"
        "blur-my-shell@aunetx"
      ];
    };

    "org/gnome/shell/extensions/user-theme" = {
      name = "WhiteSur-Dark";
    };

    # Dynamic frosted-glass blur for GNOME Quick Settings and its submenus.
    "org/gnome/shell/extensions/blur-my-shell/popup" = {
      blur = true;
      static-blur = false;
      blur-quick-settings = true;
      blur-submenus = true;
      quick-settings-corner-radius = 26;
      submenu-corner-radius = 22;
      style-popup = 2;
    };
  };

  home.packages = with pkgs; [
    blurMyShell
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
