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

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.symbols-only
  ];

  # RIMOSSO: services.git-sync (sincronizzava khuedoan/notes.git,
  # repo personale di khuedoan, non nostra).
  # Il blocco home-manager.users... era interamente dedicato a git-sync,
  # quindi è stato rimosso completamente.
}
