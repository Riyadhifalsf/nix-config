{ pkgs, ... }: {
  services.xserver.enable = true;
  services.xserver.desktopManager.xfce.enable = true;
  programs.xfconf.enable = true;
  environment.systemPackages = [ pkgs.xfce.xfce4-whiskermenu-plugin ];
}
