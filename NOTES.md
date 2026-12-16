# NOTES — Comandi quotidiani

## Ricostruzione / aggiornamento

```bash
cd /home/and/dotfiles

# Ricostruisce e attiva (sudo richiesto)
sudo nh os switch .

# Solo build, senza attivare (utile per test)
nh os build .

# Valida la configurazione (sintassi, valutazione)
nix flake check

# Aggiorna gli input del flake (nixpkgs, home-manager, ...)
nix flake update
# poi: sudo nh os switch .

# Formatta i file .nix
nix run nixpkgs#nixfmt-tree
```

## Pulizia

```bash
# Rimuove generazioni vecchie (> 30 giorni) e garbage collection
nh clean user --keep-since 30d --no-gcroots

# Garbage collection manuale (tutto ciò che non è referenziato)
sudo nix-collect-garbage -d

# Elenco generazioni sistema
sudo nix-env --list-generations --profile /nix/var/nix/profiles/system
```

## Disco e partizioni

```bash
lsblk                             # verifica layout (ESP, swap, root)
df -h                             # spazio disco
sudo fdisk -l /dev/nvme0n1        # dettaglio partizioni
sudo efibootmgr -v                # voci di boot UEFI
```

## Ibernazione / sospensione

```bash
sudo systemctl hibernate          # ibernazione immediata (salva prima!)
sudo systemctl suspend            # sospensione immediata
systemctl status systemd-suspend  # ultimo ciclo suspend
journalctl -b -u systemd-suspend  # log suspend/ibernazione
```

## Input method (fcitx5)

```bash
# Cambio layout da tastiera
#   Super+Shift+Space  → avanti
#   Super+Ctrl+Space   → indietro

# Riavvio manuale di fcitx5 (se si blocca)
fcitx5-remote -r
```

## Tastiera / terminale (kitty)

```
Super+Ctrl+C / V       copia / incolla
Ctrl+Shift+C / V       fallback
Super+Ctrl+Equal       + font
Super+Ctrl+Minus       - font
Super+Ctrl+0           reset font
Super+Ctrl+/           show scrollback (pager: less)
```

## Niri — scorciatoie principali

```
Super+Space              launcher (Noctalia)
Super+Shift+/            hotkey overlay
Super+Shift+Q            chiudi finestra
Super+H/J/K/L            focus colonna/finestra
Super+Shift+H/J/K/L      sposta colonna/finestra
Super+Ctrl+H/J/K/L       focus monitor
Super+1..9               workspace 1..9
Super+Shift+1..9         sposta colonna su workspace
Super+R                  switch preset column width
Super+F                  massimizza
Super+Shift+F            fullscreen
Super+V                  toggle floating
Super+Ctrl+Q             lock session
Super+Ctrl+E             quit Niri
Print                    screenshot
Ctrl+Print               screenshot schermo intero
Alt+Print                screenshot finestra
```

## Nix — comandi utili

```bash
# Cercare un pacchetto
nix search nixpkgs <nome>

# Shell temporanea con un pacchetto (senza installarlo)
nix-shell -p <pacchetto>
# oppure
nix shell nixpkgs#<pacchetto>

# Eseguire un comando con un pacchetto non installato
nix run nixpkgs#<pacchetto> -- <argomenti>

# Info su un flake / configurazione
nix flake show .
nix flake metadata
```

## Git (per la repo)

```bash
cd /home/and/dotfiles
git status
git add -p
git commit -m "descrizione"
git push
git pull --rebase
```

## Sistema

```bash
# Stato servizi
systemctl status
systemctl --failed

# Log recenti (boot corrente)
journalctl -b -p err
journalctl -b -u <servizio>
journalctl --user -u <servizio-utente>

# Batteria / TLP
sudo tlp-stat -s
upower -i /org/freedesktop/UPower/devices/battery_BAT0

# Temperatura / ventole
sensors
btop
```

## Dual boot con Windows

```bash
# Cambiare ordine di boot (esempio)
sudo efibootmgr -o 0001,0002,0000
# 0001 = Linux Boot Manager (systemd-boot) in cima

# Riavviare in Windows direttamente (se la voce è nel menu)
# → riavvia e scegli "Windows 11" nel menu di systemd-boot
```

## Ripristino (se qualcosa va storto)

```bash
# Se un rebuild rompe il boot: scegli una generazione precedente nel
# menu di systemd-boot (voce "NixOS - Generation N") e poi:
sudo nh os switch .           # da quella generazione
# oppure
sudo nixos-rebuild switch --rollback
```
