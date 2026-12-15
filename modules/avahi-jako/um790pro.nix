{ config, pkgs, ... }:

{
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  services.btrbk.instances."home-backup" = {
    onCalendar = "daily"; # Varmuuskopioi päivittäin (tai esim. "hourly")
    settings = {
      timestamp_format = "long";
      snapshot_preserve_min = "2d";
      snapshot_preserve = "7d 12w";
      target_preserve_min = "2d";    # "no"
      target_preserve = "14d 12w 12m";

      volume."/btr_pool" = {
        snapshot_dir = "@snapshots";
        subvolume."@home" = {
          target = "ssh://btrbk@acer-v3.local/mnt/backup/um790pro-home";
        };
      };
    } ;
  };

  # Kone 2 tunnettuihin SSH-isäntiin (täydennä ssh-keyscan-tulosteella)
  programs.ssh.knownHosts."acer-v3.local".publicKey = "ssh-ed25519 AAAA...
  KONEEN_2_HOST_AVAIN";
}

# Kone 1 = um790pro
# Kone 2 = acer-v3
# Kone 3 = nuc8i5
