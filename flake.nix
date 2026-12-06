{
  description = "A flake describing erfindergeist systems";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, disko, sops-nix }: {
    nixosConfigurations = {
      headscale = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          disko.nixosModules.disko
          sops-nix.nixosModules.sops
          ./modules
          ./hosts/headscale
        ];
      };
      werkstatt-prodesk = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          sops-nix.nixosModules.sops
          ./modules
          ./hosts/werkstatt-prodesk
        ];
      };
      werkstatt-workstation = nixpkgs-unstable.lib.nixosSystem {
        system = "x86_64-linux";
        # For single packages that break on unstable (see blender.nix).
        specialArgs.pkgsStable = nixpkgs.legacyPackages.x86_64-linux;
        modules = [
          sops-nix.nixosModules.sops
          ./modules
          ./hosts/werkstatt-workstation
        ];
      };
    };

    packages.x86_64-linux.default = self.nixosConfigurations.headscale.config.system.build.vm;
    packages.x86_64-linux.werkstatt-prodesk = self.nixosConfigurations.werkstatt-prodesk.config.system.build.vm;
    packages.x86_64-linux.werkstatt-workstation = self.nixosConfigurations.werkstatt-workstation.config.system.build.vm;
  };
}
