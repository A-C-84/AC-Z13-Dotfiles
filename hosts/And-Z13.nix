{ config, ... }:

{
  imports = [
    ../modules/cli
    ../modules/dotfiles
    ../modules/gui
    ../modules/personal
    ../modules/niri
    # 👉 NOTA: ../modules/cli va verificato in seguito per rimuovere
    # eventuali tool di programmazione (git, jujutsu, just, ecc.).
  ];

  primaryUser.username = "and";

  # Supporto 32-bit: utile per applicazioni di modellazione 3D e altri
  # software che potrebbero richiedere librerie a 32-bit.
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
  # - 32G >= 32G RAM → supporta correttamente l'ibernazione
  # - boot.resumeDevice in base/linux.nix punta a /dev/nvme0n1p2 (swap)

  # Ibernazione automatica dopo 2h di suspend
  # (chiudi il lid, dopo 2h il sistema va in ibernazione)
  systemd.sleep.settings.Sleep.HibernateDelaySec = "2h";

  services = {
    fprintd.enable = true; # lettore di impronte digitali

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
    # la tastiera (attualmente si usa il layout IT + internazionale).
  };

  security.pam.services.login.fprintAuth = false;

  # NOTA: rimossi tutti i rimandi a sway (home.file ".config/sway/...").
  # La configurazione di scala display e lid switch va fatta in Niri,
  # tipicamente in ../modules/niri o in ~/.config/niri/config.kdl.
}{ config, ... }:

{
  imports = [
    ../modules/cli
    ../modules/dotfiles
    ../modules/gui
    ../modules/personal
    ../modules/niri
  ];

  primaryUser.username = "and";

  hardware = {
    graphics = {
      enable32Bit = true;
    };
  };

  nixpkgs = {
    hostPlatform = "x86_64-linux";
    config = {
      rocmSupport = true;
    };
  };

  swapDevices = [
    {
      device = "/swapfile";
      size = 16 * 1024;
    }
  ];

  systemd.sleep.settings.Sleep.HibernateDelaySec = "3h";

  services = {
    fprintd.enable = true; # fprintd-enroll
    logind.settings.Login.HandleLidSwitch = "suspend-then-hibernate";
    upower = {
      enable = true;
      percentageAction = 4;
      criticalPowerAction = "Hibernate";
    };
    tlp = {
      enable = true;
      settings = {
        CPU_DRIVER_OPMODE_ON_BAT = "active";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        RADEON_DPM_PERF_LEVEL_ON_BAT = "low";
        PLATFORM_PROFILE_ON_BAT = "low-power";
        # Using it as a server now
        START_CHARGE_THRESH_BAT0 = 15;
        STOP_CHARGE_THRESH_BAT0 = 85;
      };
    };
    kanata = {
      enable = true;
      keyboards = {
        builtin = {
          devices = [
            "/dev/input/by-path/platform-i8042-serio-0-event-kbd"
          ];
          config = ''
            (defalias
              xcp (tap-hold-press 10 200 esc lctl)
              fn  (layer-toggle function)
            )

            (defsrc
              grv  1    2    3    4    5    6    7    8    9    0    -    =    bspc
              tab  q    w    e    r    t    y    u    i    o    p    [    ]    \
              caps a    s    d    f    g    h    j    k    l    ;    '    ret
              lsft z    x    c    v    b    n    m    ,    .    /    rsft
              lctl lmet lalt           spc            ralt rctl
            )

            (deflayer default
              _    _    _    _    _    _    _    _    _    _    _    _    _    _
              _    _    _    _    _    _    _    _    _    _    _    _    _    _
              @xcp _    _    _    _    _    _    _    _    _    _    _    _
              _    _    _    _    _    _    _    _    _    _    _    _
              _    lalt lmet           _              @fn  _
            )

            (deflayer function
              _    _    _    _    _    _    _    _    _    _    _    _    _    _
              _    _    _    _    _    _    _    _    _    _    _    _    _    _
              _    _    _    _    _    _    lft  down up   rght _    _    _
              _    _    _    _    _    _    _    _    _    _    _    _
              _    _    _              _              _    _
            )
          '';
        };
      };
    };
  };

  security.pam.services.login.fprintAuth = false;

  home-manager.users.${config.primaryUser.username}.home.file.".config/sway/config.d/hardware".text =
    ''
      output "eDP-1" {
        scale 1.333
      }

      bindswitch --reload --locked lid:on output eDP-1 disable
      bindswitch --reload --locked lid:off output eDP-1 enable
    '';
}
