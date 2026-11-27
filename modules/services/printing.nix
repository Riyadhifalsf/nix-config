{ pkgs, ... }:

{
  # Enable CUPS and register the Epson ESC/P-R driver in CUPS.
  services.printing = {
    enable = true;
    drivers = [ pkgs.epson-escpr ];
  };
}
