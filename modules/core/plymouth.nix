{ config, lib, pkgs, ... }:

let
  nixosPlymouthTheme = pkgs.stdenvNoCC.mkDerivation {
    pname = "babeh-nixos-plymouth-theme";
    version = "1.0";
    src = ../../assets/icons/nix-snowflake-white.svg;
    nativeBuildInputs = [ pkgs.imagemagick ];
    dontUnpack = true;
    installPhase = ''
      mkdir -p "$out/share/plymouth/themes/babeh-nixos"
      convert -background none "$src" -resize 176x176 "$out/share/plymouth/themes/babeh-nixos/nix-logo.png"
      cat > "$out/share/plymouth/themes/babeh-nixos/babeh-nixos.plymouth" <<'PLYMOUTH'
[Plymouth Theme]
Name=Babeh NixOS
Description=Minimal NixOS snowflake splash
ModuleName=script

[script]
ImageDir=/share/plymouth/themes/babeh-nixos
ScriptFile=/share/plymouth/themes/babeh-nixos/babeh-nixos.script
PLYMOUTH
      cat > "$out/share/plymouth/themes/babeh-nixos/babeh-nixos.script" <<'SCRIPT'
Window.SetBackgroundTopColor(0.025, 0.035, 0.055);
Window.SetBackgroundBottomColor(0.025, 0.035, 0.055);
logo_image = Image("nix-logo.png");
logo_sprite = Sprite();
logo_sprite.SetImage(logo_image);
logo_sprite.SetX(Window.GetWidth() / 2 - logo_image.GetWidth() / 2);
logo_sprite.SetY(Window.GetHeight() / 2 - logo_image.GetHeight() / 2 - 24);
SCRIPT
    '';
  };
in
{
  boot.plymouth = {
    enable = true;
    theme = "babeh-nixos";
    themePackages = [ nixosPlymouthTheme ];
  };

  # Keep the Plymouth splash visible instead of scrolling service messages.
  boot.kernelParams = [
    "quiet"
    "splash"
    "loglevel=3"
    "systemd.show_status=false"
    "rd.systemd.show_status=false"
    "udev.log_level=3"
  ];

  # Suppress verbose initrd and kernel console output during startup.
  boot.initrd.verbose = false;
  boot.consoleLogLevel = 0;
}
