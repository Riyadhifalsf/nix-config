{ pkgs, ... }: {
  # NixOS 24.11 has no first-party LXDE desktopManager module.
  # This provides an LXDE-style session from upstream LXDE components and Openbox.
  services.xserver.enable = true;
  services.xserver.windowManager.openbox.enable = true;
  services.xserver.desktopManager.session = [{
    name = "LXDE";
    bgSupport = true;
    start = ''
      exec ${pkgs.openbox}/bin/openbox-session
    '';
  }];
  environment.systemPackages = with pkgs; [
    lxpanel pcmanfm lxappearance lxmenu-data lxterminal
    gnome-themes-extra gtk-engine-murrine
  ];
}
