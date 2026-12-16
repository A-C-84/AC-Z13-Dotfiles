{ pkgs, ... }:

{
  # Lingua e locale italiano
  i18n.defaultLocale = "it_IT.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "it_IT.UTF-8";
    LC_IDENTIFICATION = "it_IT.UTF-8";
    LC_MEASUREMENT = "it_IT.UTF-8";
    LC_MONETARY = "it_IT.UTF-8";
    LC_NAME = "it_IT.UTF-8";
    LC_NUMERIC = "it_IT.UTF-8";
    LC_PAPER = "it_IT.UTF-8";
    LC_TELEPHONE = "it_IT.UTF-8";
    LC_TIME = "it_IT.UTF-8";
  };

  # Tastiera per la console TTY (utile in caso di emergenze o boot in console)
  console.keyMap = "it";

  # Pacchetti di sistema (base)
  # RIMOSSI: git, jujutsu, just (strumenti di programmazione)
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
    flake = "/home/and/dotfiles";
  };
}
