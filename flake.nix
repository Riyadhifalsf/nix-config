{
  description = "NixOS GNOME workstation with integrated Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-24.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.babeh = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./hosts/babeh/default.nix
          home-manager.nixosModules.home-manager
        ];
      };
    };
}
