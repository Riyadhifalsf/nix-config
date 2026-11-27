{ ... }:

{
  # Persistent mount for the internal 500 GB NTFS data drive.
  # The automount avoids an interactive unlock/mount prompt after login.
  fileSystems."/run/media/babeh/Local Disk" = {
    device = "/dev/disk/by-uuid/01DCBD84AE311FE0";
    fsType = "ntfs3";
    options = [
      "rw"
      "uid=1000"
      "gid=100"
      "umask=0022"
      "iocharset=utf8"
      "nofail"
      "x-systemd.automount"
      "x-systemd.device-timeout=5s"
    ];
  };
}
