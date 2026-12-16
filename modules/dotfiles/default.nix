{
  config,
  lib,
  ...
}:

let
  username = config.primaryUser.username;
  sourceRoot = ./home;

  relativeFiles = map (lib.path.removePrefix sourceRoot) (
    lib.filesystem.listFilesRecursive sourceRoot
  );
in
{
  config.home-manager.users.${username} =
    { config, ... }:

    let
      # MODIFICATO: percorso allineato a quello di nh.flake in base/default.nix
      # Repo clonata in /home/and/dotfiles (vedi nota sotto)
      checkoutRoot = "${config.home.homeDirectory}/dotfiles/modules/dotfiles/home";

      dotfiles = lib.genAttrs relativeFiles (relativePath: {
        # mkOutOfStoreSymlink: symlink diretti ai file nella repo.
        # Vantaggio: modifiche ai dotfiles immediate senza rebuild.
        # Svantaggio: il sistema non è completamente riproducibile.
        source = config.lib.file.mkOutOfStoreSymlink "${checkoutRoot}/${relativePath}";
      });
    in
    {
      home.file = dotfiles // {
        # Wallpaper
        "Pictures/Wallpapers/astronaut-jellyfish.jpg".source = builtins.fetchurl {
          url = "https://github.com/user-attachments/assets/b63195d0-7fe3-4ab5-95c7-20127123836c";
          sha256 = "1g120j4z6665j4wh2g84m4rb24gvzdxyhx9lqym68cwn8ny2j7fz";
        };
      };
    };
}
