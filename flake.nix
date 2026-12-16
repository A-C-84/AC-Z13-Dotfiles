{
  description = "And's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # RIMOSSO: darwin (non usiamo macOS)

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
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
  # AGGIUNTO: Zen Browser (non è in nixpkgs, va preso dal flake)
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  # RIMOSSO: darwin dall'elenco degli argomenti della funzione outputs
  outputs = inputs@{ nixpkgs, nixpkgs-unstable, disko, nixos-hardware, home-manager, home-manager-unstable, nixie, zen-browser, ... }:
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
  # Host principale: ThinkPad Z13
  # MODIFICATO: rinominato da "thinkpadz13" a "And-Z13"
  And-Z13 = mkHost {
    host = "And-Z13";
    system = "x86_64-linux";
    extraModules = [
      nixos-hardware.nixosModules.lenovo-thinkpad-z13-gen1
    ];
  };

  # RIMOSSI: installer, ryzentower, codeserver, codeserver2
};

      # RIMOSSO l'intero blocco darwinConfigurations = { ... };
    };
}
