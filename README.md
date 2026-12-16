# AC-Z13-Dotfiles

Configurazione **NixOS** per ThinkPad Z13 (Gen 1) in **dual boot con Windows**,
basata sui dotfiles di [khuedoan](https://github.com/khuedoan/dotfiles) e
alleggerita dagli strumenti di programmazione.

## Caratteristiche

- **NixOS 26.11** (stabile) + `nixos-hardware` per ThinkPad Z13 Gen 1
- **Niri** (compositor Wayland) + **Noctalia** (bar, launcher, lockscreen)
- **Disko** per partizionamento dichiarativo:
  - `p1` ESP 500 MB (`/boot`)
  - `p2` swap 32 GB (ibernazione, pari alla RAM)
  - `p3` root 475 GB (ext4)
  - ~475 GB **liberi** per Windows
- **Ibernazione**: `suspend-then-hibernate` con `HibernateDelaySec = 2h`
- **Locale italiano** (`it_IT.UTF-8`) + tastiera console `it`
- **Input method**: `fcitx5` con layout IT + US internazionale
- **Shell**: zsh + powerlevel10k + zinit
- **Terminale**: kitty (mod `Super+Ctrl`, fallback `Ctrl+Shift`)
- **App**: Brave, Zen Browser, OnlyOffice, Blender, LocalSend, Signal, mpv,
  zathura, kitty, Noctalia, ecc.
- **Rimossi** tutti gli strumenti di programmazione (git è tenuto per zinit e
  clone della repo)

## Requisiti

- ThinkPad Z13 (Gen 1)
- Chiavetta USB ≥ 4 GB (verrà cancellata)
- ISO di **NixOS 26.11** (x86_64) — [nixos.org/download](https://nixos.org/download)
- Da Windows: **Rufus** o **balenaEtcher** per scrivere l'ISO
- **Backup** di tutti i dati: l'installazione cancella l'intero disco
- Connessione Internet via Ethernet o Wi-Fi (per scaricare i pacchetti)

> ⚠️ **Ordine di installazione obbligatorio**: prima **NixOS** (che usa disko
> e cancella tutto il disco), poi **Windows** nello spazio libero rimasto.
> Windows riutilizzerà l'ESP esistente e si installerà accanto a NixOS.

## 1. Preparazione della USB e del BIOS

1. Scarica la ISO di NixOS 26.11.
2. Scrivi l'ISO sulla USB con **Rufus** (modalità *DD* / *GPT*) o **balenaEtcher**.
3. Sul ThinkPad, all'avvio premi **F1** (o **Enter** → *BIOS Setup*) e verifica:
   - **Secure Boot**: `Disabled` (NixOS non usa shim)
   - **Boot mode**: UEFI only
   - **Intel VT-x / AMD-V**: abilitati (opzionali, per virt-manager non più usato)
4. Salva e riavvia con **F12** → seleziona la USB.

## 2. Avvio della live e validazione del flake

Dalla live di NixOS (terminale):

```bash
# Connetti alla rete (se serve: nmcli device wifi connect "<SSID>" password "...")

# Clona la repo nella home della live
git clone https://github.com/A-C-84/AC-Z13-Dotfiles.git ~/dotfiles
cd ~/dotfiles

# Valida la configurazione (rigenera anche il flake.lock, rimosso dalla repo)
nix flake check --no-build
```

> Se `nix flake check` segnala un errore relativo a `platform`, `primaryUser`,
> `users.users.and`, o `pkgs.unofficial`, fermati e verifica i file in `base/`
> prima di procedere. Vedi la sezione *Checklist pre-installazione*.

## 3. Installazione di NixOS con disko

Individua il disco:

```bash
lsblk -d -o NAME,SIZE,MODEL
# atteso: nvme0n1 (il disco interno del Z13)
```

Installa (⚠️ **cancella tutto il disco**):

```bash
sudo disko-install \
    --write-efi-boot-entries \
    --flake ".#And-Z13" \
    --disk main /dev/nvme0n1
```

`disko-install`:
1. partiziona il disco secondo `base/linux.nix` (ESP 500M + swap 32G + root 475G);
2. formatta e monta le partizioni (il sistema installato è in `/mnt`);
3. esegue `nixos-install` con la configurazione `And-Z13`;
4. scrive le voci UEFI per `systemd-boot`.

### Posizionamento della repo prima del primo avvio

I dotfiles sono symlink che puntano a **`/home/and/dotfiles`**
(vedi `modules/dotfiles/default.nix` e `nh.flake`). Cloniamo quindi la repo
**direttamente nel sistema installato** (montato in `/mnt`), prima di
riavviare:

```bash
# Assicurati che /mnt/home/and esista (creato da nixos-install con l'utente and)
sudo mkdir -p /mnt/home/and

# Clona la repo nel percorso atteso
sudo git clone https://github.com/A-C-84/AC-Z13-Dotfiles.git /mnt/home/and/dotfiles

# Verifica
ls /mnt/home/and/dotfiles
# attesi: flake.nix, base/, modules/, hosts/, ...
```

> **Alternativa con `--extra-files`**: al posto del clone post-install puoi
> passare a `disko-install`:
> `--extra-files /home/nixos/dotfiles /home/and/dotfiles`
> (copia la repo già clonata nella live). Entrambi i metodi funzionano;
> il clone post-install è più esplicito e controllabile.

Al termine:

```bash
reboot
```

## 4. Primo avvio e verifiche

Al riavvio, **Niri** parte sul TTY 1 (tramite `zsh.loginShellInit`).
La repo è già in `/home/and/dotfiles`, quindi i symlink dei dotfiles
funzionano immediatamente.

Apri un TTY (es. `Ctrl+Alt+F2`), accedi come `and` e verifica:

```bash
cd /home/and/dotfiles

# Test rapido: rebuild con la configurazione corrente
sudo nh os switch .

# La swap deve essere nvme0n1p2 (usata da boot.resumeDevice)
lsblk
# attesi: nvme0n1p1 (vfat, /boot), nvme0n1p2 (swap), nvme0n1p3 (ext4, /)

# Test ibernazione (salva il lavoro prima!)
sudo systemctl hibernate
# Al riavvio dovresti tornare alla sessione precedente

# Enroll impronta digitale (opzionale)
fprintd-enroll
```

### Note utili

- Cambio layout tastiera (fcitx5): **`Super+Shift+Space`** (avanti),
  **`Super+Ctrl+Space`** (indietro).
- Launcher Noctalia: **`Super+Space`**.
- Terminale kitty: **`Super+Ctrl+C/V`** copia/incolla,
  **`Ctrl+Shift+C/V`** come fallback.
- Sospensione: chiusura lid → suspend; dopo 2h → ibernazione.
  Inattività: lock 5 min, screen-off 10 min, suspend 15 min (Noctalia).

## 5. Installazione di Windows nello spazio libero

1. Crea una USB di installazione di Windows 11 (Media Creation Tool da un altro PC).
2. Avvia il Z13 dalla USB Windows (**F12**).
3. In fase di installazione scegli **Installazione personalizzata** e seleziona
   lo **spazio non allocato** (~475 GB) — **non toccare** le partizioni
   esistenti (ESP, swap, root NixOS).
4. Windows installerà il suo boot manager nella ESP condivisa e creerà le sue
   partizioni nello spazio libero.
5. Al termine, Windows potrebbe diventare la voce di boot predefinita.

### Ripristinare systemd-boot come bootloader predefinito

Da NixOS (o da live USB con `chroot`), verifica le voci UEFI:

```bash
efibootmgr -v
```

Individua `Linux Boot Manager` (systemd-boot) e `Windows Boot Manager`, poi
imposta l'ordine (esempio):

```bash
sudo efibootmgr -o 0001,0002,0000
```

(adatta i numeri agli ID mostrati; il primo è quello che parte per default).

In alternativa, entra nel BIOS (F1) → *Boot* → sposta `Linux Boot Manager`
in cima.

### Aggiungere Windows al menu di systemd-boot

Di solito `systemd-boot` **rileva automaticamente** Windows se è sulla stessa
ESP (`/boot/EFI/Microsoft/Boot/bootmgfw.efi`). Se non compare nel menu,
aggiungi la voce in `base/linux.nix`:

```nix
boot.loader.systemd-boot.windows."11" = {
  title = "Windows 11";
  efiDeviceHandle = "HD0c3";  # da verificare con `map -c` nella shell UEFI
};
```

Per trovare `efiDeviceHandle`, dalla shell UEFI di systemd-boot premi `c`
(console) e digita `map -c`, oppure ispeziona `/boot/EFI/Microsoft` dopo il
mount. Poi:

```bash
sudo nh os switch .
```

## Uso quotidiano

```bash
cd /home/and/dotfiles

# Ricostruisce e attiva la configurazione
sudo nh os switch .

# Solo build (senza attivare)
nh os build .

# Aggiorna gli input del flake (nixpkgs, home-manager, ...)
nix flake update

# Valida la configurazione
nix flake check

# Formatta i file .nix
nix run nixpkgs#nixfmt-tree

# Pulizia generazioni
nh clean user --keep-since 30d --no-gcroots
```

## Struttura della repo

```
.
├── base/
│   ├── default.nix        # locale, pacchetti base, direnv, nh
│   └── linux.nix          # disko, bootloader, fcitx5, pipewire, ibernazione
├── hosts/
│   └── And-Z13.nix        # configurazione specifica dello Z13 (TLP, fprintd, scale)
├── modules/
│   ├── cli/               # utility da terminale (git, fzf, zoxide, ...)
│   ├── dotfiles/          # symlink dei dotfiles da ./home/
│   ├── gui/               # app grafiche, font, kitty, mpv, ...
│   ├── niri/              # Niri + Noctalia
│   └── personal/          # app personali (signal-desktop)
├── flake.nix
└── flake.lock             # rigenerato al primo comando Nix
```

## Checklist pre-installazione

Prima di lanciare `disko-install`, assicurati che:

- [ ] `base/default.nix` definisca l'utente `and`
      (`users.users.and = { isNormalUser = true; ... }`) e l'opzione
      `primaryUser.username` usata da `hosts/And-Z13.nix` e dai moduli.
- [ ] `platform` sia iniettato nei moduli (es.
      `_module.args.platform = pkgs.stdenv.hostPlatform;` in `base/`),
      altrimenti `nix flake check` fallisce.
- [ ] L'overlay `pkgs.unofficial` (per `pi`, `codex`, `agent-browser`) sia
      definito nel flake o in un modulo, oppure i tre pacchetti siano
      commentati in `modules/cli/default.nix`.
- [ ] `modules/gui/linux.nix` usi `inputs.zen-browser...` e `inputs` sia
      disponibile via `specialArgs` / `extraSpecialArgs` (già in `flake.nix`).
- [ ] `nix flake check --no-build` non restituisca errori.

## Note e limitazioni note

- **Secure Boot**: disabilitato (NixOS non firmato).
- **`boot.resumeDevice = "/dev/nvme0n1p2"`**: verifica dopo l'installazione
  con `lsblk` che la swap sia effettivamente `p2`.
- **`fprintAuth = false` per il login**: l'impronta è abilitata per `sudo`/PAM
  ma non per il login grafico (scelta originale di khuedoan, mantenuta).
- **Nessun display manager**: Niri parte da `zsh.loginShellInit` sul TTY 1.
  Assicurati che la shell di login di `and` sia `zsh`.
- **`/home/and/dotfiles` è obbligatorio**: è il percorso usato dai symlink dei
  dotfiles e da `nh.flake`.
- **Windows su ESP condivisa**: non formattare l'ESP dopo l'installazione di
  Windows, o perderai entrambi i bootloader.
