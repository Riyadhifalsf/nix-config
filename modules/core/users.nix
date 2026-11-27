{ config, pkgs, ... }:

{
    users.users.babeh = {
    isNormalUser = true;
    description = "BABEH";
    extraGroups = [ "networkmanager" "wheel" "kvm" "libvirtd" "adbuser" ];
    shell = pkgs.zsh;
  };

  programs.zsh.enable = true;
}
