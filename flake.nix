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
                  nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ prev.glib.dev ];
                  postInstall = (old.postInstall or "") + ''
                    theme="$out/share/gnome-shell/gnome-shell-theme.gresource"
                    if [ -f "$theme" ]; then
                      work="$TMPDIR/gdm-theme"
                      mkdir -p "$work"
                      xml="$work/gnome-shell-theme.gresource.xml"
                      printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' '<gresources>' '  <gresource prefix="/">' > "$xml"

                      while IFS= read -r resource; do
                        relative="''${resource#/}"
                        mkdir -p "$work/$(dirname "$relative")"
                        ${prev.glib.dev}/bin/gresource extract "$theme" "$resource" > "$work/$relative" || exit 1
                        printf '    <file>%s</file>\n' "$relative" >> "$xml"
                      done < <(${prev.glib.dev}/bin/gresource list "$theme")

                      mkdir -p "$work/org/gnome/shell/theme"
                      install -m 0644 ${./assets/gdm-background.jpg} "$work/org/gnome/shell/theme/gdm-background.jpg" || exit 1
                      printf '%s\n' '    <file>org/gnome/shell/theme/gdm-background.jpg</file>' >> "$xml"
                      printf '%s\n' '  </gresource>' '</gresources>' >> "$xml"

                      cat >> "$work/org/gnome/shell/theme/gnome-shell-dark.css" <<'CSS'
                    .login-dialog {
                      background-color: transparent;
                    }
                    #lockDialogGroup {
                      background: #2e3436 url("resource:///org/gnome/shell/theme/gdm-background.jpg");
                      background-size: cover;
                      background-repeat: no-repeat;
                      background-position: center;
                    }
                    CSS
                      ${prev.glib.dev}/bin/glib-compile-resources --sourcedir="$work" --target="$theme.new" "$xml" || exit 1
                      mv "$theme.new" "$theme" || exit 1
                    fi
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
