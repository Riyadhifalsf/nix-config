{ pkgs, ... }: {
  # Openbox starts the LXDE panel and PCManFM desktop in the LXDE session.
  home.file.".config/openbox/autostart".text = ''
    #!/bin/sh
    ${pkgs.lxpanel}/bin/lxpanel &
    ${pkgs.pcmanfm}/bin/pcmanfm --desktop &
  '';
}
