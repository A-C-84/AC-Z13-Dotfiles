{ pkgs, lib, ... }:

{
  # Input method per Wayland (fcitx5)
  # Layout: italiano standard + US internazionale (switchabile)
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;

      settings = {
        inputMethod = {
          "Groups/0" = {
            "Name" = "Default";
            "Default Layout" = "it";
            "DefaultIM" = "keyboard-it";
          };
          "Groups/0/Items/0" = {
            "Name" = "keyboard-it";
          };
          "Groups/0/Items/1" = {
            # US internazionale (dead keys per accenti)
            # Se questo nome non funziona, vedi nota sotto
            "Name" = "keyboard-us(intl)";
          };
        };

        globalOptions = {
          # Super+Shift+Spazio per switchare tra i layout
          "Hotkey/EnumerateForwardKeys" = {
            "0" = "Super+Shift+space"";
          };
          "Hotkey/EnumerateBackwardKeys" = {
            "0" = "Super+Ctrl+space";
          };
        };
      };
    };
  };

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Ibernazione (partizione swap da 32G)
  boot.resumeDevice = "/dev/nvme0n1p2";

  # Disko: dual boot con Windows
  # Layout: ESP 500M + swap 32G + root 475G (+ ~475G liberi per Windows)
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
          size = "475G";
          content = {
            type = "btrfs";
            extraArgs = [ "-f" ];
            subvolumes = {
              "/root" = {
                mountpoint = "/";
                mountOptions = [ "compress=zstd" "noatime" ];
              };
              "/home" = {
                mountpoint = "/home";
                mountOptions = [ "compress=zstd" "noatime" ];
              };
              "/nix" = {
                mountpoint = "/nix";
                mountOptions = [ "compress=zstd" "noatime" ];
              };
            };
          };
        };
