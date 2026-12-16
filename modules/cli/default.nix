{
  config,
  pkgs,
  platform,
  ...
}:

{
  imports = [
    ./${platform.parsed.kernel.name}.nix
  ];

  home-manager.users.${config.primaryUser.username}.home.packages = with pkgs.unstable; [
    # Utility generali
    aria2
    bat
    btop
    fd
    ffmpeg
    fzf
    imagemagick
    inetutils
    jq
    nnn
    poppler-utils
    rbw
    ripgrep
    yt-dlp
    zoxide

    (pass.withExtensions (
      ext: with ext; [
        # pass-import # TODO fix build on darwin
        pass-otp
      ]
    ))

    # Note-taking
    zk

    # AI agents (tenuti per ora, overlay pkgs.unofficial da verificare)
    pkgs.unofficial.agent-browser
    pkgs.unofficial.codex
    pkgs.unofficial.pi

    # === RIMOSSI (strumenti di programmazione) ===
    # Linguaggi / runtime:
    #   bun, cargo, go, nodejs, python314, uv
    # Kubernetes / container:
    #   k9s, kubectl, kubectl-tree, kubectx, kubernetes-helm, kustomize, dive
    # Git / code review:
    #   gh, hunk
    # Language servers:
    #   gopls, lua-language-server, nil, pyright, rust-analyzer,
    #   terraform-ls, typescript-language-server
    # Altro dev:
    #   dyff, markdown-oxide, mcporter
    # Editor:
    #   neovim (nano è già disponibile di default in NixOS)
    # Backup cloud:
    #   backblaze-b2 (rimosso: non usi Backblaze B2)
  ];
}
