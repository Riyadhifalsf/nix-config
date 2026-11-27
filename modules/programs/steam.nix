{pkgs, ...}: {
  programs.steam = {
    enable = true;
    # Keep the host on NixOS 24.11, but run Steam's FHS environment with
    # the newer glibc from the already-pinned unstable package set.
    package = pkgs.unstable.steam;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };
}
