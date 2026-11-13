{
  description = "NixOS GNOME workstation with integrated Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    # Keep the OS on 24.11, but source Google Chrome from a current channel
    # because Google's download server removes older Chrome .deb releases.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-24.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nixpkgs-unstable, home-manager, ... }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.babeh = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          {
            nixpkgs.overlays = [
              (final: prev: {
                google-chrome = (import nixpkgs-unstable {
                  inherit system;
                  config.allowUnfree = true;
                }).google-chrome;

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
                    /* Slightly translucent password field with cool blue accents. */
                    .login-dialog-prompt-entry {
                      background-color: rgba(10, 24, 48, 0.62);
                      color: #f1f6ff;
                      border: 1px solid rgba(135, 180, 230, 0.48);
                      border-radius: 10px;
                      box-shadow: inset 0 1px 0 rgba(220, 238, 255, 0.08);
                    }
                    .login-dialog-prompt-entry:focus {
                      background-color: rgba(14, 32, 60, 0.76);
                      border-color: rgba(155, 200, 248, 0.82);
                    }
                    /* Keep the lock-screen background crisp and unchanged. */
                    #lockDialogGroup {
                      background: #2e3436 url("resource:///org/gnome/shell/theme/gdm-background.jpg");
                      background-size: cover;
                      background-repeat: no-repeat;
                      background-position: center;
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
