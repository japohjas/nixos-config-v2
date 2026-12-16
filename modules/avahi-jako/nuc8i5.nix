{ config, pkgs, ... }:

{
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  fileSystems."/mnt/varmuuskopiot" = {
    device = "acer-v3.local:/mnt/backup/um790pro-home";
    fsType = "nfs";
    options = [
      "ro"
      "nfsvers=4.2"
      "_netdev"
      "noauto"
      "x-systemd.automount"
      "x-systemd.after=network-online.target"
      "x-systemd.idle-timeout=600"
      "x-systemd.mount-timeout=10"
      "timeo=14"
      "retrans=2"
    ];
  };
}


# Kone 1 = um790pro
# Kone 2 = acer-v3
# Kone 3 = nuc8i5
