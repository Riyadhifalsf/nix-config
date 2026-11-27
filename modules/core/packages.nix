{pkgs, ...}: {
  # Machine-wide tools and libraries shared by all desktop profiles.
  # User applications and desktop-session extras belong in Home Manager.
  environment.systemPackages = with pkgs; [
    neovim
    wget
    git
    fastfetch
    flatpak
    glib
    mesa
    mesa-demos
    htop
    mono
    iptables
    dnsmasq
    iptables-legacy
    smartmontools # SMART health diagnostics for HDDs and SSDs
    scrcpy # Android screen mirroring and control (available in every desktop session)
    unstable.opencode # OpenCode AI coding agent
    unstable.opencode-desktop # OpenCode desktop app
  ];

  fonts.packages = with pkgs; [
    inter
    (nerdfonts.override {fonts = ["Meslo"];})
  ];

  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "Inter" ];
    serif = [ "Inter" ];
    monospace = [ "MesloLGS Nerd Font Mono" ];
  };


  xdg.portal = {
    enable = true;
    extraPortals = [pkgs.xdg-desktop-portal-gtk];
  };
}
