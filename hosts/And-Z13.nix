{ config, lib, ... }:

{
  imports = [
    ../modules/cli
    ../modules/dotfiles
    ../modules/gui
    ../modules/personal
    ../modules/niri
  ];

  primaryUser.username = "and";

  # Supporto 32-bit: utile per applicazioni di modellazione 3D (Blender)
  # e altri software che potrebbero richiedere librerie a 32-bit.
  hardware = {
    graphics = {
      enable32Bit = true;
    };
  };

  nixpkgs = {
    hostPlatform = "x86_64-linux";
    config = {
      # rocmSupport: disabilitato per ora.
      # ROCm serve per GPU AMD discrete con carichi di calcolo (ML/rendering).
      # La iGPU Radeon 680M del Z13 Gen 1 non ne trae beneficio.
      # Riattivalo (decommentando) se in futuro ti servisse.
      # rocmSupport = true;
    };
  };

  # NOTA: swapfile rimosso.
  # La swap è ora una PARTIZIONE da 32G creata da disko (base/linux.nix),
  # configurata come resumeDevice per l'ibernazione.

  # Ibernazione automatica dopo 2h di suspend
  systemd.sleep.settings.Sleep.HibernateDelaySec = "2h";

  services = {
    fprintd.enable = true; # lettore di impronte digitali

    # Lid switch gestito da logind: suspend immediato → dopo 2h ibernazione
    logind.settings.Login.HandleLidSwitch = "suspend-then-hibernate";

    upower = {
      enable = true;
      percentageAction = 4;
      criticalPowerAction = "Hibernate";
    };

    # TLP: gestione risparmio energetico
    tlp = {
      enable = true;
      settings = {
        CPU_DRIVER_OPMODE_ON_BAT = "active";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        RADEON_DPM_PERF_LEVEL_ON_BAT = "low";
        PLATFORM_PROFILE_ON_BAT = "low-power";
        START_CHARGE_THRESH_BAT0 = 15;
        STOP_CHARGE_THRESH_BAT0 = 85;
      };
    };

    # NOTA: kanata rimosso (era una personalizzazione di khuedoan).
    # Sarà possibile reintrodurlo in futuro se necessario personalizzare
    # la tastiera (attualmente si usa il layout IT + US internazionale via fcitx5).
  };

  security.pam.services.login.fprintAuth = false;

  # Configurazione hardware-specific per Niri (sovrascrive il fallback vuoto
  # definito in modules/niri/linux.nix con lib.mkDefault "").
  home-manager.users.${config.primaryUser.username}.home.file.".config/niri/config.d/hardware.kdl".text = ''
    output "eDP-1" {
        scale 1.333
    }
  '';
}
