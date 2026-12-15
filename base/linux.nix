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
}
