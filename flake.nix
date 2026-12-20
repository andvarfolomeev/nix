{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    klupko = {
      url = "github:andvarfolomeev/klupko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agents = {
      url = "github:andvarfolomeev/agents";
      flake = false;
    };
    knock-knock = {
      url = "github:andvarfolomeev/knock-knock.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-lima = {
      url = "github:nixos-lima/nixos-lima";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nixpkgs-unstable.follows = "nixpkgs-unstable";
    };
    # без follows: хэш pnpm-deps зависит от их nixpkgs
    hermes-agent.url = "github:NousResearch/hermes-agent";
    jovian = {
      url = "github:Jovian-Experiments/Jovian-NixOS";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nix-darwin на nixpkgs-unstable: лучше покрыт кэшем
    home-manager-darwin = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    stylix-darwin = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs =
    inputs@{ nixpkgs, nix-darwin, ... }:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          secretsDir = ./secrets;
        };
        modules = [
          ./hosts/nixos/configuration.nix
          {
            nixpkgs.overlays = [
              (import ./overlays/hermes-agent.nix inputs)
              inputs.klupko.overlays.default
              (import ./overlays/agents.nix inputs)
            ];
          }
          inputs.home-manager.nixosModules.home-manager
          ./hosts/nixos/home.nix
          inputs.stylix.nixosModules.stylix
          inputs.lanzaboote.nixosModules.lanzaboote
          inputs.agenix.nixosModules.default
          inputs.knock-knock.nixosModules.default
          inputs.jovian.nixosModules.default
        ];
      };

      nixosConfigurations.utm = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        modules = [
          inputs.disko.nixosModules.disko
          ./hosts/utm/configuration.nix
          {
            nixpkgs.overlays = [
              inputs.klupko.overlays.default
              (import ./overlays/agents.nix inputs)
            ];
          }
          inputs.home-manager.nixosModules.home-manager
          ./hosts/utm/home.nix
          inputs.stylix.nixosModules.stylix
        ];
      };

      nixosConfigurations.lima = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        modules = [
          inputs.nixos-lima.nixosModules.lima
          ./hosts/lima/configuration.nix
          {
            nixpkgs.overlays = [
              inputs.klupko.overlays.default
              (import ./overlays/agents.nix inputs)
            ];
          }
          inputs.home-manager.nixosModules.home-manager
          ./hosts/utm/home.nix
          inputs.stylix.nixosModules.stylix
        ];
      };

      darwinConfigurations."andreis-MacBook-Pro" = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        modules = [
          ./hosts/andreis-MacBook-Pro/configuration.nix
          {
            nixpkgs.overlays = [
              (import ./overlays/hermes-agent.nix inputs)
              inputs.klupko.overlays.default
              (import ./overlays/agents.nix inputs)
            ];
          }
          inputs.stylix-darwin.darwinModules.stylix
          inputs.home-manager-darwin.darwinModules.home-manager
          ./hosts/andreis-MacBook-Pro/home.nix
        ];
      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
      formatter.aarch64-linux = nixpkgs.legacyPackages.aarch64-linux.nixfmt-tree;
      formatter.aarch64-darwin = inputs.nixpkgs-unstable.legacyPackages.aarch64-darwin.nixfmt-tree;
    };
}
