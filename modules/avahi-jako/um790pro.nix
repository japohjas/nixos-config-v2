{ config, pkgs, ... }:

{
  # 1. Tailscale-verkko
  services.tailscale.enable = true;
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # 2. btrbk-varmuuskopiointi acer-v3-palvelimelle
  services.btrbk.instances."home-backup" = {
    onCalendar = "daily"; # Varmuuskopioi päivittäin (tai esim. "hourly")
    settings = {
      timestamp_format = "long";
      snapshot_preserve_min = "2d";
      snapshot_preserve = "7d 12w";
      target_preserve_min = "2d";
      target_preserve = "14d 12w 12m";

      ssh_identity = "/etc/btrbk/id_ed25519";
      ssh_user = "btrbk";
      backend = "btrfs-progs-sudo";

      volume."/btr_pool" = {
        snapshot_dir = "@snapshots";
        subvolume."@home" = {
          target = "ssh://acer-v3/mnt/backup/um790pro-home";
        };
      };
    };
  };

  # Korvaa tämä acer-v3:n julkisella isäntäavaimella (pidä yhdellä rivillä!)
  programs.ssh.knownHosts."acer-v3.local".publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPe8Ck41RRiu2+V8OPsoZbeBdQh7EoyJI+lzamOniywf";
}

# Kone 1 = um790pro
# Kone 2 = acer-v3
# Kone 3 = nuc8i5
