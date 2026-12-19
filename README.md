
##### VS Code esikatselu .md: shift+ctrl+v

## Hakemistorakenne
### ~/nixos-config-v2/

```text
├── flake.nix
├── flake.lock
├── hosts/                             # LAITEKOHTAISET asetukset
│   ├── acer-v3/
│   │   ├── configuration.nix          # Imports, asennusajankohta
|   |   ├── btrfs-boot-uefi.nix        # bootloader, hostname, lokaalit, selaimet, psd, ohjelmat
│   │   └── hardware-configuration.nix # Hw-configuration
│   │
│   ├── nuc8i5/
│   |   ├── configuration.nix          # Imports, asennusajankohta
│   |   ├── backup.nix                 # nuc8i5 sisäinen 2. ssd
|   |   ├── btrfs-boot-uefi.nix        # bootloader, hostname, lokaalit, selaimet, psd, ohjelmat
│   |   └── hardware-configuration.nix # Hw-configuration
|   |
│   └── um790pro
│       ├── configuration.nix          # Imports, asennusajankohta
|       ├── btrfs-boot-uefi.nix        # bootloader, hostname, lokaalit, selaimet, psd, ohjelmat
│       └── hardware-configuration.nix # Hw-configuration
│
├── modules/                           # UUDELLEENKÄYTETTÄVÄT moduulit
│   ├── system/
│   │   ├── plasma-desktop.nix         # Plasma työpöytä
│   │   ├── backup-ext4.nix            # ssd kovalevy varmuuskopiointiin, ei käytössä    
│   │   ├── cosmic-desktop.nix         # Cosmic työpöytä
|   |   ├── fonts.nix                  # fontteja + emojit
│   │   ├── intel-nuc8i5.nix           # nuc8i5beh näytönohjainajuri, ei käytössä
│   │   ├── pctv-firmware.nix          # Hauppauge PCTV - ajuri
│   │   ├── zram-tmp.nix               # zram + /tmp RAM-muistiin
│   │   └── tvheadend.nix              # podman + tvheadend, ext4
|   |
│   ├── btrfs/
|   |   ├── btrbk-paikallinen.nix      # Varmuuskopiointi, btrfs @snapshots
|   |   ├── btrbk-usb-kayttohje.md     # Manuaali
|   |   ├── btrfs.nix                  # Alivolyymit, NOCOW, digikam, btrfs automaattinen ylläpito, siivous automaatio
|   |   └── tvheadend-btrfs.nix        # btrfs optimoitu podman + tvheadend 
|   |
│   ├── avahi-jako/                   # Valokuvien jako
|   |
│   └── home/                         # YHTEISET Home-Manager-moduulit
│      ├── gimp.nix                   # Valokuvaus
│      ├── git.nix                    #
|      ├── mpv.fast.nix               # mpv config, ei käytössä
|      ├── mpv-acer-v3.nix            # ei käytössä  
|      ├── mpv-plasma.nix             # mpv config  
|      ├── vscode.nix                 #  
│      └── yt-dlp.nix                 # ei käytössä  
│
└── users/                            # KÄYTTÄJÄKOHTAISET profiilit
    ├── helmi/
    │   └── home.nix                  # käyttäjäkohtaiset sovellukset
    ├── jari/
    |   └── home.nix
    └── paivi/
        └── home.nix    
    
```
