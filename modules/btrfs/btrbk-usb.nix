{ config, lib, pkgs, hostname, diskuuid ? "", ... }:

let
  usbBackupScript = pkgs.writeShellScriptBin "usb-backup" ''
    set -e
    echo "Tarkistetaan USB-varmuuskopiolevyä (/mnt/backup-usb)..."

    # Kysytään sudo-oikeudet heti alussa
    sudo -v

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
    trap "kill $LOG_PID 2>/dev/null || true" EXIT

    if sudo systemctl start btrbk-usb-varmuuskopio.service; then
      echo "Synkronoidaan levy..."
      sync

      # Yritetään irrottaa levy ilman salasanakyselyä (-n).
      # Jos sudo on vanhentunut (esim. yli 30 min kestäneen ensimmäisen ajon jälkeen),
      # systemd.automount irrottaa levyn automaattisesti 120 sekunnin kuluttua.
      if sudo -n umount /mnt/backup-usb 2>/dev/null; then
        echo "Varmuuskopiointi valmis! Voit nyt irrottaa USB-levyn turvallisesti."
      else
        echo "Varmuuskopiointi valmis! Sudo-istunto ehti vanhentua pitkän ajon aikana."
        echo "Odota 2 minuuttia (automount irrottaa levyn automaattisesti) tai aja: sudo umount /mnt/backup-usb"
      fi
    else
      echo "VIRHE: Varmuuskopiointi epäonnistui!"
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
    options = "compress=zstd:1,noatime,nofail";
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
    };
  };

  environment.systemPackages = lib.mkIf (diskuuid != "") [ usbBackupScript ];
}
