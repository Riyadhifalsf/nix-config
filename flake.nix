{
  description = "NixOS workstation with switchable GNOME, KDE Plasma and Hyprland profiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    desk.url = "github:fyzugx/DEsk?dir=packaging/nix";
    home-manager = {
      url = "github:nix-community/home-manager/release-24.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nixpkgs-unstable, home-manager, desk, ... }:
    let
      system = "x86_64-linux";
      unstablePkgs = import nixpkgs-unstable { inherit system; config.allowUnfree = true; };
    in
    {
      nixosConfigurations.babeh = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          {
            nixpkgs.overlays = [
              (final: prev: {
                unstable = unstablePkgs;
                # GNOME 45+ renders the GDM greeter background from the
                # compiled Shell theme, not from the desktop wallpaper dconf key.
                gnome-shell = prev.gnome-shell.overrideAttrs (old: {
                  nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ prev.glib.dev prev.imagemagick ];
                  postInstall = (old.postInstall or "") + ''
                    theme="$out/share/gnome-shell/gnome-shell-theme.gresource"
                    if [ -f "$theme" ]; then
                      work="$TMPDIR/gdm-theme"
                      mkdir -p "$work"
                      xml="$work/gnome-shell-theme.gresource.xml"
                      echo '<?xml version="1.0" encoding="UTF-8"?>' > "$xml"
                      echo '<gresources>' >> "$xml"
                      echo '  <gresource prefix="/">' >> "$xml"

                      while IFS= read -r resource; do
                        relative="''${resource#/}"
                        mkdir -p "$work/$(dirname "$relative")"
                        ${prev.glib.dev}/bin/gresource extract "$theme" "$resource" > "$work/$relative" || exit 1
                        echo "    <file>$relative</file>" >> "$xml"
                      done < <(${prev.glib.dev}/bin/gresource list "$theme")

                      mkdir -p "$work/org/gnome/shell/theme"
                      install -m 0644 ${./assets/gdm-background.jpg} "$work/org/gnome/shell/theme/gdm-background.jpg" || exit 1
                      # Generate a softly blurred copy for the login greeter.
                      ${prev.imagemagick}/bin/convert "$work/org/gnome/shell/theme/gdm-background.jpg" -blur 0x14 -quality 92 "$work/org/gnome/shell/theme/gdm-background-blurred.jpg" || exit 1
                      echo '    <file>org/gnome/shell/theme/gdm-background.jpg</file>' >> "$xml"
                      echo '    <file>org/gnome/shell/theme/gdm-background-blurred.jpg</file>' >> "$xml"
                      echo '  </gresource>' >> "$xml"
                      echo '</gresources>' >> "$xml"

                      # Match the login background and password field to the blue night wallpaper.
                      for stylesheet in gnome-shell-dark.css gnome-shell-light.css; do
                        cat >> "$work/org/gnome/shell/theme/$stylesheet" <<'CSS'
                    /* GDM login background: softly blurred blue night wallpaper. */
                    .login-dialog {
                      background: #101b32 url("resource:///org/gnome/shell/theme/gdm-background-blurred.jpg");
                      background-size: cover;
                      background-repeat: no-repeat;
                      background-position: center;
                    }
                    /* Frosted-glass password form shown after selecting a profile. */
                    .login-dialog-prompt,
                    .login-dialog-prompt-container {
                      background-color: rgba(255, 255, 255, 0.10);
                      background-image: none;
                      -st-background-effect: blur;
                      border: 1px solid rgba(255, 255, 255, 0.72);
                      border-radius: 16px;
                      box-shadow:
                        inset 0 1px 0 rgba(255, 255, 255, 0.30),
                        0 10px 30px rgba(0, 0, 0, 0.22);
                      padding: 12px;
                    }
                    .login-dialog-prompt-entry {
                      background-color: rgba(8, 18, 34, 0.30) !important;
                      background-image: none;
                      color: #ffffff;
                      border: 1px solid rgba(255, 255, 255, 0.82);
                      border-radius: 12px;
                      box-shadow:
                        inset 0 1px 0 rgba(255, 255, 255, 0.22),
                        0 3px 12px rgba(0, 0, 0, 0.14);
                      caret-color: #ffffff;
                      selection-background-color: rgba(255, 255, 255, 0.30);
                    }
                    .login-dialog-prompt-entry:focus {
                      background-color: rgba(8, 18, 34, 0.42) !important;
                      border: 1px solid rgba(255, 255, 255, 0.98);
                      box-shadow:
                        inset 0 1px 0 rgba(255, 255, 255, 0.30),
                        0 0 0 2px rgba(255, 255, 255, 0.12);
                    }
                    /* All GDM actions (Back, Cancel, Not Listed, and prompt buttons)
                       share a translucent frosted-glass surface and white outline. */
                    .login-dialog button,
                    .login-dialog .button,
                    .login-dialog .cancel-button,
                    .login-dialog .login-dialog-button,
                    .login-dialog .login-dialog-prompt-button,
                    .login-dialog .login-dialog-not-listed-button,
                    .login-dialog .modal-dialog-button-box .button,
                    .login-dialog .login-dialog-user-list-item .button {
                      color: #ffffff;
                      background-color: rgba(255, 255, 255, 0.10) !important;
                      background-image: none !important;
                      -st-background-effect: blur;
                      border: 1px solid rgba(255, 255, 255, 0.72) !important;
                      outline: none !important;
                      border-radius: 12px;
                      box-shadow:
                        inset 0 1px 0 rgba(255, 255, 255, 0.28),
                        0 4px 14px rgba(0, 0, 0, 0.18);
                      text-shadow: 0 1px 6px rgba(0, 0, 0, 0.28);
                      transition-duration: 180ms;
                    }
                    .login-dialog button:hover,
                    .login-dialog .button:hover,
                    .login-dialog .cancel-button:hover,
                    .login-dialog .login-dialog-button:hover,
                    .login-dialog .login-dialog-prompt-button:hover,
                    .login-dialog .login-dialog-not-listed-button:hover,
                    .login-dialog .modal-dialog-button-box .button:hover {
                      background-color: rgba(255, 255, 255, 0.20) !important;
                      border-color: rgba(255, 255, 255, 0.96) !important;
                      box-shadow:
                        inset 0 1px 0 rgba(255, 255, 255, 0.38),
                        0 6px 18px rgba(0, 0, 0, 0.22);
                    }
                    .login-dialog button:focus,
                    .login-dialog .button:focus,
                    .login-dialog .cancel-button:focus,
                    .login-dialog .login-dialog-button:focus,
                    .login-dialog .login-dialog-prompt-button:focus,
                    .login-dialog .login-dialog-not-listed-button:focus,
                    .login-dialog .modal-dialog-button-box .button:focus {
                      border-color: #ffffff !important;
                      box-shadow:
                        inset 0 1px 0 rgba(255, 255, 255, 0.38),
                        0 0 0 2px rgba(255, 255, 255, 0.20),
                        0 6px 18px rgba(0, 0, 0, 0.20);
                    }
                    /* Not Listed also gets a little extra glass depth. */
                    .login-dialog-not-listed-button {
                      background-color: rgba(255, 255, 255, 0.08) !important;
                    }
                    .login-dialog-not-listed-button {
                      background-color: rgba(255, 255, 255, 0.08);
                      color: #ffffff;
                    }
                    .login-dialog-not-listed-button:hover {
                      background-color: rgba(255, 255, 255, 0.16);
                      border-color: rgba(255, 255, 255, 0.82);
                    }
                    /*
                     * GDM 47 profile tiles use this exact nested selector.
                     * Keep the idle tile fully transparent; add a subtle
                     * frosted-glass treatment only for hover and selection.
                     */
                    .login-dialog-user-list-view .login-dialog-user-list {
                      background-color: transparent;
                    }
                    .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item {
                      background-color: transparent !important;
                      background-image: none;
                      border: 1px solid transparent;
                      border-radius: 18px;
                      box-shadow: none;
                      padding: 12px 18px;
                      color: #ffffff;
                      transition-duration: 180ms;
                    }
                    .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:focus,
                    .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:selected {
                      background-color: rgba(255, 255, 255, 0.12) !important;
                      background-image: none;
                      -st-background-effect: blur;
                      border: 1px solid rgba(255, 255, 255, 0.92) !important;
                      outline: none !important;
                      border-radius: 18px;
                      box-shadow:
                        inset 0 1px 0 rgba(255, 255, 255, 0.30),
                        0 8px 24px rgba(0, 0, 0, 0.18);
                    }
                    .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:hover {
                      background-color: rgba(255, 255, 255, 0.08) !important;
                      background-image: none;
                      -st-background-effect: blur;
                      border: 1px solid rgba(255, 255, 255, 0.62) !important;
                      outline: none !important;
                      border-radius: 18px;
                    }
                    .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item .user-icon,
                    .login-dialog .user-widget .user-icon {
                      background-color: rgba(255, 255, 255, 0.08) !important;
                      background-image: none;
                      -st-background-effect: blur;
                      border: 1px solid rgba(255, 255, 255, 0.78) !important;
                      outline: none !important;
                      border-radius: 999px;
                      box-shadow:
                        0 3px 14px rgba(0, 0, 0, 0.24),
                        inset 0 1px 0 rgba(255, 255, 255, 0.24);
                    }
                    .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:focus .user-icon,
                    .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:selected .user-icon,
                    .login-dialog .user-widget .user-icon {
                      border-color: rgba(255, 255, 255, 0.92) !important;
                      box-shadow:
                        0 0 0 1px rgba(255, 255, 255, 0.16),
                        0 3px 14px rgba(0, 0, 0, 0.24),
                        inset 0 1px 0 rgba(255, 255, 255, 0.26) !important;
                    }
                    .login-dialog .user-widget .user-widget-label {
                      color: #ffffff;
                      text-shadow: 0 1px 8px rgba(0, 0, 0, 0.35);
                    }
                    /* Keep the lock-screen background crisp and unchanged. */
                    #lockDialogGroup {
                      background: #2e3436 url("resource:///org/gnome/shell/theme/gdm-background.jpg");
                      background-size: cover;
                      background-repeat: no-repeat;
                      background-position: center;
                    }

                    /*
                     * GNOME Shell's Adwaita CSS uses -st-accent-color for
                     * nearly every focused/selected outline. Scope it to GDM
                     * so every such accent becomes neutral white here.
                     */
                    .login-dialog {
                      -st-accent-color: #ffffff !important;
                      -st-accent-fg-color: #101b32 !important;
                    }
                    .login-dialog .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:focus,
                    .login-dialog .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:selected {
                      background-color: rgba(255, 255, 255, 0.12) !important;
                      border-color: rgba(255, 255, 255, 0.96) !important;
                      box-shadow:
                        inset 0 1px 0 rgba(255, 255, 255, 0.34),
                        0 0 0 1px rgba(255, 255, 255, 0.20),
                        0 8px 24px rgba(0, 0, 0, 0.18) !important;
                      outline: none !important;
                    }
                    .login-dialog .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:logged-in .user-icon {
                      border-color: rgba(255, 255, 255, 0.98) !important;
                      box-shadow:
                        0 0 0 1px rgba(255, 255, 255, 0.30),
                        0 3px 14px rgba(0, 0, 0, 0.24),
                        inset 0 1px 0 rgba(255, 255, 255, 0.30) !important;
                    }
                    .login-dialog .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:logged-in .user-icon StIcon {
                      background-color: rgba(255, 255, 255, 0.12) !important;
                      color: #ffffff !important;
                    }
                    .login-dialog .login-dialog-prompt-entry:focus,
                    .login-dialog .login-dialog-button.cancel-button:focus,
                    .login-dialog .login-dialog-button.switch-user-button:focus,
                    .login-dialog .login-dialog-button.login-dialog-session-list-button:focus,
                    .login-dialog .button:focus {
                      border-color: rgba(255, 255, 255, 0.98) !important;
                      box-shadow:
                        inset 0 1px 0 rgba(255, 255, 255, 0.34),
                        0 0 0 2px rgba(255, 255, 255, 0.24),
                        0 6px 18px rgba(0, 0, 0, 0.20) !important;
                      outline: none !important;
                    }
                    .login-dialog .login-dialog-prompt-entry:focus {
                      background-color: rgba(8, 18, 34, 0.42) !important;
                    }
                    .login-dialog .login-dialog-button.cancel-button,
                    .login-dialog .login-dialog-button.switch-user-button,
                    .login-dialog .login-dialog-button.login-dialog-session-list-button,
                    .login-dialog .login-dialog-not-listed-button,
                    .login-dialog .modal-dialog-button-box .modal-dialog-button,
                    .login-dialog .button {
                      color: #ffffff !important;
                      background-color: rgba(255, 255, 255, 0.10) !important;
                      background-image: none !important;
                      border: 1px solid rgba(255, 255, 255, 0.76) !important;
                      border-radius: 12px !important;
                      box-shadow:
                        inset 0 1px 0 rgba(255, 255, 255, 0.28),
                        0 4px 14px rgba(0, 0, 0, 0.18) !important;
                      text-shadow: 0 1px 6px rgba(0, 0, 0, 0.28);
                    }
                    .login-dialog .login-dialog-button.cancel-button:hover,
                    .login-dialog .login-dialog-button.switch-user-button:hover,
                    .login-dialog .login-dialog-button.login-dialog-session-list-button:hover,
                    .login-dialog .login-dialog-not-listed-button:hover,
                    .login-dialog .modal-dialog-button-box .modal-dialog-button:hover,
                    .login-dialog .button:hover {
                      background-color: rgba(255, 255, 255, 0.20) !important;
                      border-color: rgba(255, 255, 255, 0.98) !important;
                    }
                    .login-dialog .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item,
                    .login-dialog .login-dialog-user-list-view .login-dialog-user-list .login-dialog-user-list-item:hover {
                      outline: none !important;
                    }
                    CSS
                      done
                      ${prev.glib.dev}/bin/glib-compile-resources --sourcedir="$work" --target="$theme.new" "$xml" || exit 1
                      mv "$theme.new" "$theme" || exit 1
                    fi

                    # GNOME Shell scans extensions from its own compiled-in data directory.
                    # Bundle this custom extension into the Shell output, not only systemPackages.
                    extension_dir="$out/share/gnome-shell/extensions/desktop-commander-toggle@babeh"
                    mkdir -p "$extension_dir"
                    cp ${./extensions/desktop-commander-toggle}/metadata.json ${./extensions/desktop-commander-toggle}/extension.js "$extension_dir/"

                    keyboard_extension_dir="$out/share/gnome-shell/extensions/on-screen-keyboard-toggle@babeh"
                    mkdir -p "$keyboard_extension_dir"
                    cp ${./extensions/on-screen-keyboard-toggle}/metadata.json ${./extensions/on-screen-keyboard-toggle}/extension.js "$keyboard_extension_dir/"

                    menus_extension_dir="$out/share/gnome-shell/extensions/menus-panel@babeh"
                    mkdir -p "$menus_extension_dir"
                    cp ${./extensions/menus-panel}/metadata.json ${./extensions/menus-panel}/extension.js "$menus_extension_dir/"

                    lazy_extension_dir="$out/share/gnome-shell/extensions/lazy-workspaces@babeh"
                    mkdir -p "$lazy_extension_dir/schemas"
                    cp ${./extensions/lazy-workspaces}/metadata.json ${./extensions/lazy-workspaces}/extension.js "$lazy_extension_dir/"
                    cp ${./extensions/lazy-workspaces}/schemas/org.gnome.shell.extensions.lazy-workspaces.gschema.xml "$lazy_extension_dir/schemas/"
                    ${prev.glib.dev}/bin/glib-compile-schemas "$lazy_extension_dir/schemas"
                  '';
                });
              })
            ];
          }
          ./hosts/babeh/default.nix
          home-manager.nixosModules.home-manager
        ];
      };
    };
}
