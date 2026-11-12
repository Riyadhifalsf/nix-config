{
  description = "NixOS GNOME workstation with integrated Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    # Keep the OS on 24.11, but source Google Chrome from a current channel
    # because Google's download server removes older Chrome .deb releases.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-24.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nixpkgs-unstable, home-manager, ... }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.babeh = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          {
            nixpkgs.overlays = [
              (final: prev: {
                google-chrome = (import nixpkgs-unstable {
                  inherit system;
                  config.allowUnfree = true;
                }).google-chrome;
              })
            ];
          }
          ./hosts/babeh/default.nix
          home-manager.nixosModules.home-manager
        ];
      };
    };
}
