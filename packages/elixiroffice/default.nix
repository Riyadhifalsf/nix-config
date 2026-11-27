{ lib
, stdenvNoCC
, writeShellApplication
, appimage-run
, curl
, jq
, coreutils
, gnugrep
, gawk
, gnused
, util-linux
, libnotify
, procps
}:
let
  launcher = writeShellApplication {
    name = "elixiroffice";
    runtimeInputs = [ appimage-run ];
    text = ''
      appimage="''${XDG_DATA_HOME:-$HOME/.local/share}/elixiroffice/ElixirOffice.AppImage"
      if [ ! -x "$appimage" ]; then
        echo "ElixirOffice is not installed yet. Run: elixiroffice-update --update" >&2
        exit 1
      fi
      exec appimage-run "$appimage" "$@"
    '';
  };
  updater = writeShellApplication {
    name = "elixiroffice-update";
    runtimeInputs = [ curl jq coreutils gnugrep gawk gnused util-linux libnotify procps ];
    text = builtins.readFile ./update.sh;
  };
in
stdenvNoCC.mkDerivation {
  pname = "elixiroffice-nixos-integration";
  version = "1";
  dontUnpack = true;
  installPhase = ''
    mkdir -p "$out/bin" "$out/share/applications" "$out/share/icons/hicolor/512x512/apps"
    ln -s ${launcher}/bin/elixiroffice "$out/bin/elixiroffice"
    ln -s ${updater}/bin/elixiroffice-update "$out/bin/elixiroffice-update"
    install -m 0644 ${./icon.png} "$out/share/icons/hicolor/512x512/apps/elixiroffice.png"
    cat > "$out/share/applications/elixiroffice.desktop" <<'DESKTOP'
[Desktop Entry]
Name=ElixirOffice
Comment=Office suite for Word, Excel and PowerPoint documents
Exec=elixiroffice %U
Icon=elixiroffice
StartupWMClass=org.elixiroffice.desktop
Terminal=false
Type=Application
Categories=Office;WordProcessor;Spreadsheet;Presentation;
StartupNotify=true
MimeType=application/vnd.openxmlformats-officedocument.wordprocessingml.document;application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;application/vnd.openxmlformats-officedocument.presentationml.presentation;application/vnd.oasis.opendocument.text;application/vnd.oasis.opendocument.spreadsheet;application/vnd.oasis.opendocument.presentation;application/msword;application/vnd.ms-excel;application/vnd.ms-powerpoint;application/rtf;text/plain;text/csv;
DESKTOP
  '';
  meta = with lib; {
    description = "ElixirOffice desktop app with NixOS launcher and GitHub release updater";
    homepage = "https://github.com/leag1234/ElixirOffice";
    license = licenses.agpl3Plus;
    platforms = [ "x86_64-linux" ];
  };
}
