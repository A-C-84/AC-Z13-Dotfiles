{ pkgs, lib, ... }:
{
  # RIMOSSO: boot.binfmt.emulatedSystems (non serve emulare altre architetture)
  # RIMOSSO: services.virtualisation.podman
  # RIMOSSO: virtualisation.docker
  # RIMOSSO: services.tailscale
  # RIMOSSO: services.openssh

  # Bootloader: systemd-boot (UEFI) — default NixOS
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # AGGIUNTO: supporto ibernazione (swap partizionata)
  # Verifica dopo l'installazione con `lsblk` che la swap sia effettivamente p2
  boot.resumeDevice = "/dev/nvme0n1p2";

  # Disko: partizionamento per dual boot con Windows
  # Layout previsto:
  #   p1: ESP  (500M)  → /boot
  #   p2: swap (32G)   → supporto ibernazione (RAM = 32G)
  #   p3: root (475G)  → /
  #   ~475G liberi per Windows (da installare dopo NixOS)
  #
  # I prefissi numerici ("01-", "02-", "03-") forzano l'ordine alfabetico
  # così da garantire che p1=ESP, p2=swap, p3=root.
  disko.devices.disk.main = {
    device = "/dev/nvme0n1";
    type = "disk";
    content = {
      type = "gpt";
      partitions = {
        "01-ESP" = {
          size = "500M";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
          };
        };
        "02-swap" = {
          size = "32G";
          content = {
            type = "swap";
          };
        };
        "03-root" = {
          # MODIFICATO: da "100%" a "475G" per lasciare spazio a Windows
          size = "475G";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };

  # Voce Windows da ABILITARE DOPO aver installato Windows:
  # boot.loader.systemd-boot.windows."11" = {
  #   title = "Windows 11";
  #   efiDeviceHandle = "HD0c3";  # verifica con `map -c` nella shell UEFI
  # };
}{ config, pkgs, ... }:

let
  username = config.primaryUser.username;
in

{
  disko.devices = {
    disk = {
      main = {
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            boot = {
              size = "1M";
              type = "EF02"; # for grub MBR
            };
            ESP = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            root = {
              size = "100%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };
    };
  };

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
      timeout = 0;
    };
    plymouth.enable = true;
    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "udev.log_level=3"
    ];
    binfmt.emulatedSystems = [ "aarch64-linux" ];
  };

  hardware = {
    enableAllHardware = true;
    bluetooth.enable = true;
  };

  networking = {
    nftables.enable = true;
    networkmanager = {
      enable = true;
    };
    firewall = {
      checkReversePath = "loose";
    };
  };

  systemd = {
    services = {
      NetworkManager-wait-online = {
        enable = false;
      };
    };
  };

  time.timeZone = "Asia/Ho_Chi_Minh";

  services = {
    openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
      };
    };
    blueman.enable = true;
    tailscale.enable = true;
    gvfs.enable = true;
    ratbagd.enable = true;
  };

  programs = {
    nix-ld.enable = true;
    mosh.enable = true;
  };

  security = {
    rtkit.enable = true;
    tpm2.enable = true;
  };

  virtualisation = {
    podman = {
      enable = true;
      dockerCompat = true;
      dockerSocket.enable = true;
      autoPrune = {
        enable = true;
        flags = [
          "--all"
          "--volumes"
        ];
      };
    };

    vmVariant = {
      virtualisation.qemu.options = [
        "-device virtio-vga-gl"
        "-display gtk,gl=on"
      ];
      users.users.${username}.password = "testvm";
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?

  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [
      "podman"
      "libvirtd"
      "networkmanager"
      config.security.tpm2.tssGroup
      "video"
      "wheel"
    ];
    openssh.authorizedKeys.keys = import ./authorized-keys.nix;
    shell = pkgs.zsh;

    # The risk is negligible here, since this is a strong random passphrase,
    # we don't permit SSH password login, and we'll change the password after
    # first login anyway. Regenerate the hash with:
    # nix run nixpkgs#mkpasswd -- -m yescrypt
    initialHashedPassword = "$y$j9T$LX5f3hwLPHXEmG0xZKTGh0$mlYLz3NiNAvaFhKkyHJ.YEDc8OL6LUo48UvQCD2vZb0";
  };

  home-manager.users.${username} = {
    home.stateVersion = "23.05";
    services.ssh-tpm-agent.enable = true;
  };
}
