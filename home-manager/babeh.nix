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
    iconVariant = "apple";
    panelOpacity = "45";
    panelSize = "default";
  }).overrideAttrs (old: {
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

    # Compact macOS traffic lights: small solid circles without glyphs.
    # Place macOS traffic lights on the left in close/minimize/maximize order.
    gtk3.extraCss = ''
      /* GTK3: tiny macOS traffic-light dots; remove WhiteSur icon artwork. */
      headerbar .titlebutton,
      headerbar .titlebutton.close,
      headerbar .titlebutton.minimize,
      headerbar .titlebutton.maximize,
      headerbar .titlebutton.close:hover,
      headerbar .titlebutton.minimize:hover,
      headerbar .titlebutton.maximize:hover,
      headerbar .titlebutton.close:backdrop,
      headerbar .titlebutton.minimize:backdrop,
      headerbar .titlebutton.maximize:backdrop,
      headerbar .titlebutton.close:backdrop:hover,
      headerbar .titlebutton.minimize:backdrop:hover,
      headerbar .titlebutton.maximize:backdrop:hover,
      headerbar .titlebutton.close:active,
      headerbar .titlebutton.minimize:active,
      headerbar .titlebutton.maximize:active,
      headerbar .titlebutton.close:focus,
      headerbar .titlebutton.minimize:focus,
      headerbar .titlebutton.maximize:focus {
        min-width: 6px !important;
        min-height: 6px !important;
        max-width: 6px !important;
        max-height: 6px !important;
        padding: 0 !important;
        margin: 0 2px !important;
        border: 0 !important;
        border-radius: 999px !important;
        background-image: none !important;
        box-shadow: none !important;
      }
      headerbar .titlebutton image {
        min-width: 0 !important;
        min-height: 0 !important;
        max-width: 0 !important;
        max-height: 0 !important;
        -gtk-icon-size: 0px;
        opacity: 0 !important;
      }
      headerbar .titlebutton.close,
      headerbar .titlebutton.close:hover,
      headerbar .titlebutton.close:backdrop,
      headerbar .titlebutton.close:backdrop:hover {
        background-color: #ff5f57 !important;
        background-image: radial-gradient(circle, #ff5f57 0%, #ff5f57 100%) !important;
      }
      headerbar .titlebutton.minimize,
      headerbar .titlebutton.minimize:hover,
      headerbar .titlebutton.minimize:backdrop,
      headerbar .titlebutton.minimize:backdrop:hover {
        background-color: #febc2e !important;
        background-image: radial-gradient(circle, #febc2e 0%, #febc2e 100%) !important;
      }
      headerbar .titlebutton.maximize,
      headerbar .titlebutton.maximize:hover,
      headerbar .titlebutton.maximize:backdrop,
      headerbar .titlebutton.maximize:backdrop:hover {
        background-color: #28c840 !important;
        background-image: radial-gradient(circle, #28c840 0%, #28c840 100%) !important;
      }
      /* Force macOS traffic-light fills after WhiteSur theme rules. */
      headerbar button.titlebutton.close,
      headerbar button.titlebutton.close:hover,
      headerbar button.titlebutton.close:active,
      headerbar button.titlebutton.close:backdrop,
      headerbar button.titlebutton.close:backdrop:hover {
        background: #ff5f57 !important;
        background-image: none !important;
        color: #ff5f57 !important;
      }
      headerbar button.titlebutton.minimize,
      headerbar button.titlebutton.minimize:hover,
      headerbar button.titlebutton.minimize:active,
      headerbar button.titlebutton.minimize:backdrop,
      headerbar button.titlebutton.minimize:backdrop:hover {
        background: #febc2e !important;
        background-image: none !important;
        color: #febc2e !important;
      }
      headerbar button.titlebutton.maximize,
      headerbar button.titlebutton.maximize:hover,
      headerbar button.titlebutton.maximize:active,
      headerbar button.titlebutton.maximize:backdrop,
      headerbar button.titlebutton.maximize:backdrop:hover {
        background: #28c840 !important;
        background-image: none !important;
        color: #28c840 !important;
      }
    '';

    # GTK4 / WhiteSur sets 16px button artwork and 16px minimums. Override the
    # exact button states, including their background images, not just the child image.
    gtk4.extraCss = ''
      /* KGX 47 uses GTK4 + VTE 0.78. Apply real inset to the terminal node. */
      vte-terminal,
      vte-terminal.terminal {
        padding: 20px 28px !important;
        background-clip: padding-box;
      }

      /* GTK4/libadwaita window controls: compact macOS traffic-light dots. */
      windowcontrols > button.close,
      windowcontrols > button.close:hover,
      windowcontrols > button.close:active,
      windowcontrols > button.close:focus,
      windowcontrols > button.close:backdrop,
      windowcontrols > button.close:backdrop:hover,
      windowcontrols > button.minimize,
      windowcontrols > button.minimize:hover,
      windowcontrols > button.minimize:active,
      windowcontrols > button.minimize:focus,
      windowcontrols > button.minimize:backdrop,
      windowcontrols > button.minimize:backdrop:hover,
      windowcontrols > button.maximize,
      windowcontrols > button.maximize:hover,
      windowcontrols > button.maximize:active,
      windowcontrols > button.maximize:focus,
      windowcontrols > button.maximize:backdrop,
      windowcontrols > button.maximize:backdrop:hover,
      headerbar windowcontrols > button.close,
      headerbar windowcontrols > button.minimize,
      headerbar windowcontrols > button.maximize,
      windowcontrols button.close,
      windowcontrols button.minimize,
      windowcontrols button.maximize {
        min-width: 6px !important;
        min-height: 6px !important;
        max-width: 6px !important;
        max-height: 6px !important;
        padding: 0 !important;
        margin: 0 3px !important;
        border: 0 !important;
        border-radius: 999px !important;
        background-image: none !important;
        background-size: 6px 6px !important;
        box-shadow: none !important;
      }

      windowcontrols button.close,
      windowcontrols button.close:hover,
      windowcontrols button.close:backdrop,
      windowcontrols button.close:backdrop:hover,
      headerbar windowhandle box windowcontrols button.close,
      headerbar windowhandle box windowcontrols button.close:backdrop {
        background-color: #ff5f57 !important;
        background-image: radial-gradient(circle, #ff5f57 0%, #ff5f57 100%) !important;
      }
      windowcontrols button.minimize,
      windowcontrols button.minimize:hover,
      windowcontrols button.minimize:backdrop,
      windowcontrols button.minimize:backdrop:hover,
      headerbar windowhandle box windowcontrols button.minimize,
      headerbar windowhandle box windowcontrols button.minimize:backdrop {
        background-color: #febc2e !important;
        background-image: radial-gradient(circle, #febc2e 0%, #febc2e 100%) !important;
      }
      windowcontrols button.maximize,
      windowcontrols button.maximize:hover,
      windowcontrols button.maximize:backdrop,
      windowcontrols button.maximize:backdrop:hover,
      headerbar windowhandle box windowcontrols button.maximize,
      headerbar windowhandle box windowcontrols button.maximize:backdrop {
        background-color: #28c840 !important;
        background-image: radial-gradient(circle, #28c840 0%, #28c840 100%) !important;
      }

      windowcontrols > button > image,
      headerbar windowcontrols button > image {
        min-width: 0 !important;
        min-height: 0 !important;
        max-width: 0 !important;
        max-height: 0 !important;
        -gtk-icon-size: 0px;
        padding: 0 !important;
        margin: 0 !important;
        opacity: 0 !important;
      }
      /* Force GTK4/libadwaita traffic-light colors over WhiteSur artwork. */
      headerbar windowcontrols button.close,
      headerbar windowcontrols button.close:hover,
      headerbar windowcontrols button.close:active,
      headerbar windowcontrols button.close:backdrop,
      headerbar windowcontrols button.close:backdrop:hover,
      windowcontrols button.close,
      windowcontrols button.close:hover,
      windowcontrols button.close:active,
      windowcontrols button.close:backdrop,
      windowcontrols button.close:backdrop:hover {
        background: #ff5f57 !important;
        background-image: none !important;
        color: #ff5f57 !important;
      }
      headerbar windowcontrols button.minimize,
      headerbar windowcontrols button.minimize:hover,
      headerbar windowcontrols button.minimize:active,
      headerbar windowcontrols button.minimize:backdrop,
      headerbar windowcontrols button.minimize:backdrop:hover,
      windowcontrols button.minimize,
      windowcontrols button.minimize:hover,
      windowcontrols button.minimize:active,
      windowcontrols button.minimize:backdrop,
      windowcontrols button.minimize:backdrop:hover {
        background: #febc2e !important;
        background-image: none !important;
        color: #febc2e !important;
      }
      headerbar windowcontrols button.maximize,
      headerbar windowcontrols button.maximize:hover,
      headerbar windowcontrols button.maximize:active,
      headerbar windowcontrols button.maximize:backdrop,
      headerbar windowcontrols button.maximize:backdrop:hover,
      windowcontrols button.maximize,
      windowcontrols button.maximize:hover,
      windowcontrols button.maximize:active,
      windowcontrols button.maximize:backdrop,
      windowcontrols button.maximize:backdrop:hover {
        background: #28c840 !important;
        background-image: none !important;
        color: #28c840 !important;
      }

      /* Last-resort compact sizing for libadwaita's actual windowcontrols
         buttons. Target the whole control row so theme padding cannot keep
         the hit areas visually oversized. */
      headerbar windowcontrols,
      windowcontrols {
        min-height: 10px !important;
        padding: 0 !important;
        margin: 0 !important;
        -gtk-icon-size: 0px;
      }
      headerbar windowcontrols > button,
      windowcontrols > button {
        min-width: 8px !important;
        max-width: 8px !important;
        min-height: 8px !important;
        max-height: 8px !important;
        padding: 0 !important;
        margin: 0 3px !important;
        border-width: 0 !important;
        border-radius: 50% !important;
        font-size: 0 !important;
        -gtk-icon-size: 0px;
        box-shadow: none !important;
      }
      headerbar windowcontrols > button > *,
      windowcontrols > button > * {
        min-width: 0 !important;
        max-width: 0 !important;
        min-height: 0 !important;
        max-height: 0 !important;
        padding: 0 !important;
        margin: 0 !important;
        opacity: 0 !important;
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
