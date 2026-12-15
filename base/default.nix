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
}
