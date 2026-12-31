{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    pwndbg.url = "github:pwndbg/pwndbg";

    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nix-flatpak, home-manager, ... }@inputs:
  let
    # Everything shared lives in configuration.nix; per-machine bits in ../hosts
    mkHost = host: nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix
        host
        nix-flatpak.nixosModules.nix-flatpak
        home-manager.nixosModules.home-manager
      ];
    };
  in
  {
    # Names match each machine's hostname, so `rebuild` picks the right one.
    nixosConfigurations = {
      nixos = mkHost ../hosts/swift;
      legion = mkHost ../hosts/legion;
    };
  };
}
