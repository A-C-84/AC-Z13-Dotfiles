{ config, pkgs, inputs, ... }:

{
  # RIMOSSO: i18n.inputMethod (fcitx5-bamboo, IME vietnamita di khuedoan)

  programs = {
    dconf.enable = true;
    # RIMOSSO: virt-manager (scelta: sistema minimale, niente VM)
    gpu-screen-recorder.enable = true;   # TENUTO su tua conferma
  };

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
  };

  services = {
    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };
  };

  # RIMOSSO: virtualisation.libvirtd (legato a virt-manager)

  home-manager.users.${config.primaryUser.username} = {
    home = {
      packages = [
        # Browser
        pkgs.unstable.brave
        inputs.zen-browser.packages.${pkgs.system}.default   # AGGIUNTO: Zen Browser

        # Utilità e multimedia
        pkgs.unstable.gnome-sound-recorder
        pkgs.unstable.kdePackages.kdeconnect-kde
        pkgs.libnotify
        pkgs.mpv
        pkgs.unstable.onlyoffice-desktopeditors
        pkgs.pavucontrol
        pkgs.pcmanfm
        pkgs.unstable.piper              # TENUTO su tua conferma
        pkgs.xdg-utils
        pkgs.zathura
        pkgs.unstable.kitty

        # AGGIUNTI su tua richiesta
        pkgs.unstable.blender
        pkgs.unstable.localsend

        # RIMOSSI:
        #   pkgs.unstable.zed-editor (editor di codice)
        #   pkgs.unofficial.t3code-desktop (tool di coding AI)
      ];

      pointerCursor = {
        enable = true;
        name = "Adwaita";
        package = pkgs.adwaita-icon-theme;
      };
    };

    # RIMOSSO: services.voxtype (trascrizione vocale solo inglese,
    # personalizzazione di khuedoan)
  };
}
