{ config, lib, pkgs, ... }:

{
  # Sisäinen Samsung SSD 500G (ext4)
  # Kiinteästi tietokoneen sisällä (SATA-väylässä)
  # lsblk -f
  # UUID:925bd2ce-a873-4fa3-b056-4abd4d913f65
  fileSystems."/mnt/backup" = {
    device = "/dev/disk/by-uuid/925bd2ce-a873-4fa3-b056-4abd4d913f65";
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
