# NixOS + btrbk: Käyttö- ja palautusohje (Flake + erillinen USB-moduuli)

Tämä ohje kattaa uuden USB-varmuuskopiolevyn alustuksen, Flake-käyttöönoton (`nuc8i5` ja `toshiba-l300`), päivittäisen varmuuskopioinnin `usb-backup`-komennolla, yksittäisten tiedostojen ja koko `@home`-alivoluumin palautuksen sekä liitteenä lopullisen NixOS-moduulin.

---

## 1. Uuden USB-levyn osiointi ja alustus (tehdään kerran)

> **Varoitus:** Nämä komennot tyhjentävät valitun levyn kokonaan. Tarkista huolella oikea laitenimi (esim. `/dev/sdb`), ettet tyhjennä tietokoneen omaa päälevyä.

1. **Selvitä USB-levyn laitenimi** (korvaa alla `sdX` omalla levylläsi):
   ```bash
   lsblk
   ```

2. **Luo GPT-osiotaulukko ja koko levyn kattava osio:**
   ```bash
   sudo umount /dev/sdX* 2>/dev/null
   sudo parted /dev/sdX -- mklabel gpt
   sudo parted /dev/sdX -- mkpart primary btrfs 0% 100%
   ```

3. **Alusta osio Btrfs-muotoon ja anna nimeksi `backup-usb`:**
   ```bash
   sudo mkfs.btrfs -f -L backup-usb /dev/sdX1
   ```

4. **Hae uuden osion UUID** ja päivitä se `flake.nix`-tiedoston `diskuuid`-parametriin:
   ```bash
   lsblk -f /dev/sdX1
   ```

5. **Lisää moduuli Gitin seurantaan ja päivitä NixOS:**
   ```bash
   git add btrbk-usb.nix flake.nix
   sudo nixos-rebuild switch --flake .#nuc8i5
   ```
   *(Toshiba-koneella: `sudo nixos-rebuild switch --flake .#toshiba-l300`)*

---

## 2. Päivittäinen varmuuskopiointi ulkoiselle USB-levylle

1. **Kytke USB-levy koneeseen.** Levy ilmestyy myös Dolphinin vasempaan sivupalkkiin nimellä `backup-usb` (`x-gvfs-show`).
2. **Aja varmuuskopiointi päätteessä yhdellä komennolla:**
   ```bash
   usb-backup
   ```

### Mitä komento tekee automaattisesti?
* Kysyy `sudo`-salasanan heti alussa ja pitää istunnon hengissä koko siirron ajan (vaikka ensiajo kestäisi yli 30 minuuttia).
* Nollaa mahdollisen aiemman automount-virhetilan ja liittää USB-levyn polkuun `/mnt/backup-usb`.
* Luo laitekohtaisen alikansion `/mnt/backup-usb/<hostname>` (`preStart`) ja asettaa sille `btrbk:btrbk`-oikeudet.
* Näyttää siirron etenemisen reaaliajassa päätteessä.
* Synkronoi levyvälimuistin (`sync`) ja irrottaa levyn (`umount`) välittömästi ajon päätyttyä.
* **Jos kansio on auki Dolphinissa:** Skripti ei pysähdy virheeseen, vaan ilmoittaa levyn olevan yhä auki. Kun suljet kansion Dolphinissa, `systemd.automount` irrottaa levyn automaattisesti 2 minuutin (`120s`) kuluttua – tai voit klikata Dolphinin sivupalkin **Irrota (Eject)** -kuvaketta heti.

---

## 3. Vedosten tarkistaminen ja hallinta

* **Listaa kaikki paikalliset ja USB-levyn varmuuskopiot** (kun USB-levy on kiinni):
  ```bash
  sudo btrbk -c /etc/btrbk/usb-varmuuskopio.conf list
  ```
* **Simuloi varmuuskopiointi (dryrun) tekemättä muutoksia:**
  ```bash
  sudo btrbk -c /etc/btrbk/usb-varmuuskopio.conf dryrun
  ```
* **Tarkista Btrfs-alivoluumit** (erilliset alivoluumit kuten `tvheadend-tallenteet`, `VideoDownloader` ja `digikam` ohitetaan automaattisesti):
  ```bash
  sudo btrfs subvolume list / | grep -v "@snapshots"
  ```

---

## 4. Yksittäisten tiedostojen palauttaminen

### A. Paikallisesta tilannevedoksesta (`/btr_pool/@snapshots`)
Paikalliset tilannevedokset ovat välittömästi luettavissa ilman USB-levyä:
```bash
ls -la /btr_pool/@snapshots
cp -a /btr_pool/@snapshots/@home.20261211T000000+0200/jari/Asiakirjat/tiedosto.txt ~/Asiakirjat/
```

### B. Ulkoiselta USB-levyltä (`/mnt/backup-usb/<hostname>`)
1. Kytke USB-levy koneeseen ja avaa kansio Dolphinissa tai päätteessä:
   ```bash
   ls -la /mnt/backup-usb/$(hostname)
   ```
2. Kopioi tiedosto takaisin kotikansioosi:
   ```bash
   cp -a /mnt/backup-usb/$(hostname)/@home.20261211T120000+0200/jari/Asiakirjat/tiedosto.txt ~/Asiakirjat/
   ```
3. Irrota levy lopuksi Dolphinin sivupalkista tai komennolla `sudo umount /mnt/backup-usb`.

> **Huomio `psd.service`-käyttäjälle (selainprofiilit):** Jos palautat selainprofiilia (esim. `~/.mozilla` tai `~/.config/chromium`), sulje selain ja pysäytä `psd` ensin (`systemctl --user stop psd.service`), jotta RAM-muistissa oleva profiili ei ylikirjoita palautettuja tiedostoja. Käynnistä palvelu lopuksi uudelleen (`systemctl --user start psd.service`).

---

## 5. Koko `@home`-alivoluumin palautus vakavan levyrikon jälkeen

### Vaihtoehto A: Palautus paikallisesta tilannevedoksesta (päälevy toimii)
1. Kirjaudu ulos graafisesta työpöydästä ja siirry tekstikonsoliin (`Ctrl + Alt + F3`), kirjaudu sisään `root`-tunnuksella (tai käytä NixOS Live-USB-tikkua).
2. Varmista, ettei `@home` ole käytössä, ja siirrä nykyinen viallinen `@home` sivuun:
   ```bash
   umount /home
   mv /btr_pool/@home /btr_pool/@home_rikki
   ```
3. Luo uusi kirjoitettava `@home`-alivoluumi valitusta tilannevedoksesta:
   ```bash
   btrfs subvolume snapshot /btr_pool/@snapshots/@home.20261211T000000+0200 /btr_pool/@home
   ```
4. Liitä ja käynnistä järjestelmä uudelleen:
   ```bash
   mount /home
   reboot
   ```
5. Kun olet varmistanut kaiken toimivan, poista vanha alivoluumi:
   ```bash
   sudo btrfs subvolume delete /btr_pool/@home_rikki
   ```

### Vaihtoehto B: Palautus USB-levyltä uuteen levyyn / asennukseen
1. Käynnistä kone NixOS Live-USB-tikulta ja liitä uusi Btrfs-juuri sekä USB-varmuuskopiolevy:
   ```bash
   mkdir -p /mnt/uusi_pool /mnt/usb
   mount -o subvolid=5 /dev/nvme0n1p2 /mnt/uusi_pool
   mount /dev/disk/by-uuid/USB-LEVYN-UUID /mnt/usb
   ```
2. Jos uudella levyllä on tyhjä `@home`-alivoluumi, poista se ensin:
   ```bash
   btrfs subvolume delete /mnt/uusi_pool/@home
   ```
3. Siirrä tuorein varmuuskopio USB-levyltä uudelle levylle (`btrfs send` / `btrfs receive`):
   ```bash
   btrfs send /mnt/usb/nuc8i5/@home.20261211T120000+0200 | btrfs receive /mnt/uusi_pool/
   ```
4. Luo vastaanotetusta vedoksesta kirjoitettava `@home`-alivoluumi ja poista väliaikainen vedos:
   ```bash
   btrfs subvolume snapshot /mnt/uusi_pool/@home.20261211T120000+0200 /mnt/uusi_pool/@home
   btrfs subvolume delete /mnt/uusi_pool/@home.20261211T120000+0200
   ```
5. Luo lopuksi tyhjät alivoluumit eriytetyille kansioille, jotta ne eivät kuormita tulevia tilannevedoksia:
   ```bash
   btrfs subvolume create /mnt/uusi_pool/@home/jari/Lataukset/tvheadend-tallenteet
   btrfs subvolume create /mnt/uusi_pool/@home/jari/Lataukset/VideoDownloader
   btrfs subvolume create /mnt/uusi_pool/@home/jari/.local/share/digikam
   chown -R 1000:100 /mnt/uusi_pool/@home/jari
   ```

---

## 6. Ongelmanratkaisu

* **Tarkista viimeisimmän USB-ajon lokit:**
  ```bash
  journalctl -u btrbk-usb-varmuuskopio.service -n 50
  ```
* **Tarkista levyn liitostila ja automount:**
  ```bash
  systemctl status mnt-backup.mount 'mnt-backup\x2dusb.automount'
  findmnt /mnt/backup-usb
  ```

---

## Liite: NixOS-moduuli (`btrbk-usb.nix`)

> Muista käyttää `flake.nix`-tiedostossa parametrin nimenä **`diskuuid`** (esim. `specialArgs = { inherit inputs hostname username diskuuid; };`).

```nix
{ config, lib, pkgs, hostname, diskuuid ? "", ... }:

let
  usbBackupScript = pkgs.writeShellScriptBin "usb-backup" ''
    set -e
    echo "Tarkistetaan USB-varmuuskopiolevyä (/mnt/backup-usb)..."

    # Kysytään sudo-oikeudet heti alussa ja pidetään istunto hengissä ajon ajan
    sudo -v
    while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
    SUDO_PID=$!

    LOG_PID=""
    cleanup() {
      kill $LOG_PID 2>/dev/null || true
      kill $SUDO_PID 2>/dev/null || true
    }
    trap cleanup EXIT

    # Nollataan mahdollinen aiempi automount-virhetila ennen liitoksen tarkistusta
    sudo systemctl restart 'mnt-backup\x2dusb.automount' 2>/dev/null || true

    # Herätetään systemd.automount ja tarkistetaan että levy on liitetty
    if ! ls /mnt/backup-usb >/dev/null 2>&1 || ! ${pkgs.util-linux}/bin/mountpoint -q /mnt/backup-usb; then
      echo "VIRHE: USB-varmuuskopiolevyä ei löydy tai sitä ei voitu liittää!"
      echo "Varmista, että levy (UUID: ${diskuuid}) on kytketty koneeseen."
      exit 1
    fi

    echo "Levy havaittu! Käynnistetään varmuuskopiointi (älä irrota levyä)..."

    # Näytetään btrbk-ohjelman tulosteet reaaliajassa
    journalctl _SYSTEMD_UNIT=btrbk-usb-varmuuskopio.service SYSLOG_IDENTIFIER=btrbk -o cat -n 0 -f &
    LOG_PID=$!

    if sudo systemctl start btrbk-usb-varmuuskopio.service; then
      echo "Synkronoidaan levy..."
      sync

      # Irrotetaan levy siististi. Jos kansio on auki esim. Dolphinissa ("target is busy"),
      # ei kaaduta virheeseen vaan ilmoitetaan asiasta selkeästi.
      if sudo umount /mnt/backup-usb 2>/dev/null; then
        echo ""
        echo "✅ Varmuuskopiointi valmis ja levy irrotettu! Voit nyt irrottaa USB-johdon turvallisesti."
      else
        echo ""
        echo "✅ Varmuuskopiointi valmis! Levy on yhä käytössä (esim. auki Dolphinissa)."
        echo "Sulje kansio (automount irrottaa levyn 2 min kuluttua) tai klikkaa Dolphinin 'Irrota'-kuvaketta."
      fi
    else
      echo ""
      echo "❌ Varmuuskopiointi epäonnistui! Tarkista loki: journalctl -u btrbk-usb-varmuuskopio.service -n 30"
      exit 1
    fi
  '';
in
{
  systemd.tmpfiles.rules = lib.mkIf (diskuuid != "") [
    "d /mnt/backup-usb 0755 root root -"
  ];

  systemd.mounts = lib.mkIf (diskuuid != "") [{
    what = "/dev/disk/by-uuid/${diskuuid}";
    where = "/mnt/backup-usb";
    type = "btrfs";
    # x-gvfs-show tuo levyn näkyviin Dolphinin laitelistaukseen
    options = "compress=zstd:1,noatime,discard=async,nofail,x-gvfs-show";
  }];

  systemd.automounts = lib.mkIf (diskuuid != "") [{
    where = "/mnt/backup-usb";
    wantedBy = [ "multi-user.target" ];
    automountConfig.TimeoutIdleSec = "120s";
  }];

  services.btrbk.instances."usb-varmuuskopio" = lib.mkIf (diskuuid != "") {
    onCalendar = null; # Ajetaan vain käsin usb-backup-komennolla
    settings = {
      timestamp_format = "long";
      snapshot_preserve_min = "2d";
      # Sama säilytys kuin paikallisissa snapshoteissa, jotta tämä ajo ei siivoa viikkosnapshotteja pois
      snapshot_preserve = "7d 12w";
      target_preserve_min = "no";
      target_preserve = "14d 12w 12m";
      volume."/btr_pool" = {
        subvolume = "@home";
        snapshot_dir = "@snapshots";
        target = "/mnt/backup-usb/${hostname}";
      };
    };
  };

  systemd.services."btrbk-usb-varmuuskopio" = lib.mkIf (diskuuid != "") {
    serviceConfig = {
      AmbientCapabilities = [ "CAP_DAC_READ_SEARCH" ];
      ReadWritePaths = [ "/mnt/backup-usb" ];
    };
    preStart = ''
      mkdir -p /mnt/backup-usb/${hostname}
      chown btrbk:btrbk /mnt/backup-usb/${hostname}
    '';
  };

  environment.systemPackages = lib.mkIf (diskuuid != "") [ usbBackupScript ];
}
```
