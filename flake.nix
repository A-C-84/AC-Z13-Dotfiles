{
  description = "And's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # RIMOSSO: darwin (non usiamo macOS)

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    home-manager = {
      url = "github:nix-community/home-manager/release-25.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager-unstable = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nixie = {
      url = "github:wolfgangwalther/nixie";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # 👉 SE nel tuo flake.nix originale ci sono altri input, aggiungili qui
  };

  # RIMOSSO: darwin dall'elenco degli argomenti della funzione outputs
  outputs = inputs@{ nixpkgs, nixpkgs-unstable, disko, nixos-hardware, home-manager, home-manager-unstable, nixie, ... }:
    let
      # Helper per creare la configurazione NixOS di un host
      mkHost = { host, system ? "x86_64-linux", extraModules ? [] }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/${host}.nix          # ⚠️ il file host deve essere in hosts/<nome>.nix
            ./base/default.nix
            ./base/linux.nix
            disko.nixosModules.disko
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = { inherit inputs; };
              };
            }
          ] ++ extraModules;
        };
    in
    {
      nixosConfigurations = {
        # Host per installazione iniziale (utile con nixos-anywhere)
        installer = mkHost {
          host = "installer";
          system = "x86_64-linux";
        };

        # Host principale: ThinkPad Z13
        # MODIFICATO: rinominato da "thinkpadz13" a "And-Z13"
        And-Z13 = mkHost {
          host = "And-Z13";
          system = "x86_64-linux";
          extraModules = [
            nixos-hardware.nixosModules.lenovo-thinkpad-z13-gen1
          ];
        };

        # RIMOSSI: ryzentower, codeserver, codeserver2
      };

      # RIMOSSO l'intero blocco darwinConfigurations = { ... };
    };
}{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    darwin = {
      url = "github:lnl7/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager-unstable = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    jovian = {
      url = "github:Jovian-Experiments/Jovian-NixOS";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    nixie.url = "github:khuedoan/nixie";
  };

  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
  };

  outputs =
    inputs@{
      nixpkgs,
      nixpkgs-unstable,
      darwin,
      disko,
      nixos-hardware,
      home-manager,
      home-manager-unstable,
      nixie,
      ...
    }:
    let
      packageOverlay =
        final: prev:
        let
          system = final.stdenv.hostPlatform.system;
        in
        {
          unstable = import nixpkgs-unstable {
            inherit system;
            config = prev.config;
          };

          unofficial = inputs.llm-agents.packages.${system};
        };

      baseModules = [
        ./base
        {
          nixpkgs.overlays = [ packageOverlay ];
        }
      ];

      mkHost =
        {
          host,
          system,
          nixpkgsSource ? nixpkgs,
          homeManagerSource ? home-manager,
          extraModules ? [ ],
        }:
        let
          platform = nixpkgsSource.lib.systems.elaborate system;
          builder = if platform.isDarwin then darwin.lib.darwinSystem else nixpkgsSource.lib.nixosSystem;
          systemModules =
            if platform.isDarwin then
              [
                homeManagerSource.darwinModules.home-manager
              ]
            else
              [
                disko.nixosModules.disko
                homeManagerSource.nixosModules.home-manager
              ];
        in
        builder {
          inherit system;
          specialArgs = {
            inherit inputs platform;
          };
          modules =
            baseModules
            ++ systemModules
            ++ extraModules
            ++ [
              {
                networking.hostName = host;
              }
              ./hosts/${host}.nix
            ];
        };
    in
    {
      nixosConfigurations = {
        installer = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            nixie.nixosModules.nixie-agent
            ./hosts/installer.nix
          ];
        };
        ryzentower = mkHost {
          host = "ryzentower";
          system = "x86_64-linux";
          nixpkgsSource = nixpkgs-unstable;
          homeManagerSource = home-manager-unstable;
        };
        thinkpadz13 = mkHost {
          host = "thinkpadz13";
          system = "x86_64-linux";
          extraModules = [
            nixos-hardware.nixosModules.lenovo-thinkpad-z13-gen1
          ];
        };
        codeserver = mkHost {
          host = "codeserver";
          system = "x86_64-linux";
        };
        codeserver2 = mkHost {
          host = "codeserver2";
          system = "aarch64-linux";
        };
      };

      darwinConfigurations = {
        "MacBookPro" = mkHost {
          host = "MacBookPro";
          system = "aarch64-darwin";
        };
        "AS-GXL19NXYYQ" = mkHost {
          host = "AS-GXL19NXYYQ";
          system = "aarch64-darwin";
        };
        macos-test = mkHost {
          host = "macos-test";
          system = "aarch64-darwin";
        };
      };

      devShells = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = [
              pkgs.just
              pkgs.nh
            ]
            ++ nixpkgs.lib.optionals (system == "x86_64-linux") [
              nixie.packages.${system}.default
              pkgs.nixos-anywhere
            ];
          };
        }
      );
    };
}
