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
      sleep 0.2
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
  # Koko moduuli aktivoituu vain, jos koneelle on määritelty diskuuid
  config = lib.mkIf (diskuuid != "") {
    # Luodaan liitospisteen juurikansio
    systemd.tmpfiles.rules = [
      "d /mnt/backup-usb 0755 root root -"
    ];

    # USB-levyn liitosasetukset (zstd-pakkaus, TRIM-tuki, ei estä käynnistystä jos levy irti)
    systemd.mounts = [{
      what = "/dev/disk/by-uuid/${diskuuid}";
      where = "/mnt/backup-usb";
      type = "btrfs";
      # x-gvfs-show tuo levyn näkyviin Dolphinin laitelistaukseen
      options = "compress=zstd:1,noatime,discard=async,nofail,x-gvfs-show";
    }];

    # Automaattinen liitos käytettäessä ja irrotus 2 minuutin käyttämättömyyden jälkeen
    systemd.automounts = [{
      where = "/mnt/backup-usb";
      wantedBy = [ "multi-user.target" ];
      automountConfig.TimeoutIdleSec = "120s";
    }];

    services.btrbk.instances."usb-varmuuskopio" = {
      onCalendar = null; # Ajetaan vain käsin usb-backup-komennolla
      settings = {
        timestamp_format = "long";
        # Jaettu lukitustiedosto paikallisten snapshotien kanssa rinnakkaisajojen estämiseksi
        lockfile = "/run/btrbk/btrbk.lock";
        # Luo uuden paikallisen snapshotin joka kerta kun ajat usb-backup, ja lähettää sen USB-levylle
        snapshot_create = "always";
        snapshot_preserve_min = "2d";
        # Sama säilytys kuin paikallisissa snapshoteissa, jotta tämä ajo ei siivoa viikkosnapshotteja pois
        snapshot_preserve = "7d 12w";
        # Varmistaa, että myös saman päivän sisällä tehdyt manuaaliset ajot lähetetään USB-levylle
        target_preserve_min = "2d";
        target_preserve = "14d 12w 12m";
        volume."/btr_pool" = {
          snapshot_dir = "@snapshots";
          # Target on määriteltävä alilohkona subvolume-määrityksen sisällä, jotta NixOS luo oikean conf-rakenteen
          subvolume."@home" = {
            target."/mnt/backup-usb/${hostname}" = {};
          };
        };
      };
    };

    systemd.services."btrbk-usb-varmuuskopio" = {
      serviceConfig = {
        # Antaa btrbk-käyttäjälle oikeuden lukea kaikkien käyttäjien yksityiset tiedostot (esim. ~/.ssh)
        AmbientCapabilities = [ "CAP_DAC_READ_SEARCH" ];
        # Luo /run/btrbk-kansion btrbk-käyttäjälle ja säilyttää sen palveluiden välillä
        RuntimeDirectory = "btrbk";
        RuntimeDirectoryPreserve = "yes";
        # Sallii kirjoituksen ProtectSystem=strict -hiekkalaatikosta huolimatta
        ReadWritePaths = [
          "/mnt/backup-usb"
          "/btr_pool/@snapshots"
        ];
        # Luo konekohtaisen alikansion USB-levylle root-oikeuksilla (+-etuliite) ennen ajoa
        ExecStartPre = [
          "+${pkgs.coreutils}/bin/mkdir -p /mnt/backup-usb/${hostname}"
          "+${pkgs.coreutils}/bin/chown btrbk:btrbk /mnt/backup-usb/${hostname}"
        ];
      };
    };

    environment.systemPackages = [ usbBackupScript ];
  };
}

# ==============================================================================
# YLLÄPITO- JA VIANETSINTÄKOMENNOT
# ==============================================================================
#
# 1. Varmuuskopion ajo (kytke USB-levy kiinni ja aja):
#    usb-backup
#
# 2. Generoidun btrbk-konfiguraation tarkistus:
#    cat /etc/btrbk/usb-varmuuskopio.conf
#
# 3. Kuivaharjoittelu (herätä ensin automount komennolla ls /mnt/backup-usb):
#    ls /mnt/backup-usb && sudo -u btrbk btrbk -c /etc/btrbk/usb-varmuuskopio.conf -v dryrun
#
# 4. Palvelun lokien tarkastelu:
#    sudo journalctl -u btrbk-usb-varmuuskopio.service -n 50 --no-pager
#
# 5. USB-levyllä olevien tilannevedosten listaus:
#    ls /mnt/backup-usb && sudo btrfs subvolume list /mnt/backup-usb
