{ pkgs, ... }:
{
  # MODIFICATO: rimossi git, jujutsu, just
  # 👉 SE il tuo file originale aveva altri pacchetti, aggiungili qui
  environment.systemPackages = with pkgs; [
    curl
    tmux
    tree
    unzip
    watch
  ];

  # MANTENUTO: direnv + nix-direnv
  programs.direnv.enable = true;
  programs.direnv.nix-direnv.enable = true;

  # MANTENUTO: nh (Nix Helper)
  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    # MODIFICATO: aggiorna il percorso con quello reale della tua repo dopo il clone
    flake = "/home/and/dotfiles";
  };
}{
  config,
  lib,
  pkgs,
  platform,
  ...
}:

{
  imports = [
    ./${platform.parsed.kernel.name}.nix
  ];

  options.primaryUser = {
    username = lib.mkOption {
      type = lib.types.str;
      description = "Local account username for this host.";
    };
  };

  config = {
    environment.systemPackages = with pkgs; [
      curl
      git
      jujutsu
      just
      tmux
      tree
      unzip
      watch
    ];

    programs = {
      zsh.enable = true;
      nh = {
        enable = true;
        clean = {
          enable = true;
          extraArgs = "--keep-since 30d --no-gcroots";
        };
      };
      direnv = {
        enable = true;
        silent = true;
      };
    };

    nix = {
      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        trusted-users = [
          config.primaryUser.username
        ];
      };
    };

    home-manager = {
      useUserPackages = true;
      useGlobalPkgs = true;
    };
  };
}
