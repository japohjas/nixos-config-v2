{ pkgs, ... }:

{
  services.btrbk.instances."paikalliset-snapshotit" = {
    onCalendar = "daily";
    settings = {
      timestamp_format = "long";
      lockfile = "/run/btrbk/btrbk.lock";
      snapshot_preserve_min = "2d";
      snapshot_preserve = "7d 12w";
      volume."/btr_pool" = {
        subvolume = "@home";
        snapshot_dir = "@snapshots";
      };
    };
  };

  systemd.services."btrbk-paikalliset-snapshotit".serviceConfig = {
    AmbientCapabilities = [ "CAP_DAC_READ_SEARCH" ];
    RuntimeDirectory = "btrbk";
    RuntimeDirectoryPreserve = "yes";
  };

  environment.systemPackages = [ pkgs.btrbk ];
}


# Paikallinen ja USB-varmuuskopiointisi pelaavat saumattomasti yhteen, sillä molemmat
# käyttävät samaa aikaleimamuotoa (timestamp_format = "long"),
# samaa kohdekansiota (/btr_pool/@snapshots) ja identtisiä säilytysrajoja (7d 12w).

# Jaettu tilannevedoshistoria: Molemmat instanssit lukevat ja hallinnoivat samoja
# @home.YYYYMMDD...-nimisiä tilannevedoksia hakemistossa /btr_pool/@snapshots.

# Inkrementaalinen kopiointi toimii ristiin: Kun ajat usb-backup, btrbk osaa hyödyntää
# myös paikalliset-snapshotit-palvelun aiemmin luomia tilannevedoksia yhteisenä kantana (parent),
# jolloin USB-levylle siirretään aina vain muuttuneet tiedot.

# Ei turhaa siivousta: Koska snapshot_preserve ja snapshot_preserve_min ovat molemmissa samat
# (7d 12w ja 2d), kumpikaan ajo ei poista toisen luomia vanhempia tilannevedoksia ennenaikaisesti.

# Lukitustiedosto (lockfile): Jos paikalliset-snapshotit on sattumalta käynnissä täsmälleen sillä
# hetkellä, kun käynnistät usb-backup-skriptin, jälkimmäinen voi epäonnistua Btrfs- tai btrbk-lukituksen vuoksi.
# Estetään tämä lisäämällä lukitustiedosto (RuntimeDirectory) molempiin tiedostoihin rinnakkaisajojen estämiseksi
# lockfile = "/run/btrbk/btrbk.lock";
# RuntimeDirectory = "btrbk";
# RuntimeDirectoryPreserve = "yes";

# Konfiguraation testaus (dryrun)
# sudo btrbk -c /etc/btrbk/paikalliset-snapshotit.conf dryrun

# Palvelun koekäyttö:
# sudo systemctl start btrbk-paikalliset-snapshotit.service
# sudo systemctl status btrbk-paikalliset-snapshotit.service

# Ajastimen tarkistus:
# systemctl list-timers btrbk-*



