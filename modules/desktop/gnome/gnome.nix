{
  services.xserver.enable = true;
  services.xserver.desktopManager.gnome.enable = true;

  # Keep traditional scrolling instead of natural/reversed scrolling.
  services.libinput.enable = true;
  services.libinput.touchpad.naturalScrolling = false;
}
