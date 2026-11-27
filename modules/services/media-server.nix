{ pkgs, ... }:

{
  # Mount the private Proxmox SMB share on demand.
  # The mountpoint appears in GNOME Files as "Media Server".
  boot.supportedFilesystems = [ "cifs" ];
  environment.systemPackages = [ pkgs.cifs-utils ];

  fileSystems."/mnt/Media Server" = {
    device = "//100.120.115.62/private";
    fsType = "cifs";
    options = [
      "credentials=/home/babeh/.config/smb/private-credentials"
      "uid=1000"
      "gid=100"
      "file_mode=0644"
      "dir_mode=0755"
      "iocharset=utf8"
      "vers=3.1.1"
      "_netdev"
      "nofail"
      "x-systemd.automount"
      "x-systemd.requires=tailscaled.service"
      "x-systemd.after=tailscaled.service"
      "x-systemd.idle-timeout=600"
      "x-systemd.mount-timeout=30s"
      "x-systemd.device-timeout=10s"
    ];
  };
}
