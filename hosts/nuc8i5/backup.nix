{ config, lib, pkgs, ... }:

{
  # Sisäinen Samsung SSD 500G (ext4)
  # Kiinteästi kotelon sisällä (SATA-väylässä)
  # lsblk -f
  # UUID:
  fileSystems."/mnt/backup" = {
    device = "/dev/disk/by-uuid/<uuid>";
    fsType = "ext4";
    options = [
      "defaults"                    # Liitetään normaalisti käynnistyksen yhteydessä
      "nofail"                      # Estää vikatilan (emergency mode), jos levy hajoaa tai irrotetaan
      "noatime"                     # Vähentää turhaa kirjoitusta ja pidentää SSD:n ikää
      "x-mount.mkdir"               # Luo /mnt/backup-kansion automaattisesti
      "x-systemd.device-timeout=5"  # Ei hidasta käynnistystä turhaan vikatilanteessa
      "x-gvfs-show"                 # Näyttää levyn graafisen tiedostonhallinnan sivupalkissa
    ];
  };
}
