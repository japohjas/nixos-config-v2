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
    options = [ "x-systemd.automount" "noauto" "x-systemd.idle-timeout=600" ];
  };
}

# Kone 1 = um790pro
# Kone 2 = acer-v3
# Kone 3 = nuc8i5
