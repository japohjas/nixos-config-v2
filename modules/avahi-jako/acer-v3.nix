{ config, pkgs, ... }:

{
  # 1. Tailscale-verkko (sallii SSH- ja NFS-liikenteen Tailscale-verkossa suoraan)
  # services.tailscale.enable = true;
  # networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # 2. Sisäinen Samsung SSD 1 Tt (btrfs) varmuuskopioille
  fileSystems."/mnt/backup" = {
    device = "/dev/disk/by-uuid/b26e4416-2db7-40c5-b0b8-49058ea3f175";
    fsType = "btrfs";
    options = [
      "defaults"
      "nofail"
      "noatime"
      "discard=async"
      "compress=zstd:1"
      "x-mount.mkdir"
      "x-systemd.device-timeout=5"
      "x-gvfs-show"
    ];
  };

  # 3. SSH-palvelin
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
    };
  };

  environment.systemPackages = with pkgs; [ btrbk btrfs-progs ];

  # 4. Rajattu käyttäjä btrbk-vastaanotolle
  users.users.btrbk.openssh.authorizedKeys.keys = [
    # Liitä tähän um790pro-koneen /etc/btrbk/id_ed25519.pub sisältö:
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEryPrYvJcdDZaDWIhv3APP5h7xrIlUvcOXlTCx2GpBY root@um790pro"
  ];

  # Salli btrbk-käyttäjän ajaa btrfs-komentoja ilman salasanaa
  security.sudo.extraRules = [{
    users = [ "btrbk" ];
    commands = [
      { command = "${pkgs.btrfs-progs}/bin/btrfs"; options = [ "NOPASSWD" ]; }
      { command = "/run/current-system/sw/bin/btrfs"; options = [ "NOPASSWD" ]; }
    ];
  }];

  # Luo btrbk-kohdekansio automaattisesti oikeilla oikeuksilla
  systemd.tmpfiles.rules = [
    "d /mnt/backup/um790pro-home 0755 btrbk btrbk -"
    "z /mnt/backup 0755 root root -"
  ];

  # 5. Palvelu, joka päivittää suhteellisen symlinkin uusimpaan @home-snapshotiin
  systemd.services.paivita-kuvalinkki = {
    description = "Paivita symlink uusimpaan btrbk @home-kansioon";
    unitConfig.ConditionPathExists = "/mnt/backup/um790pro-home";
    serviceConfig = {
      Type = "oneshot";
      WorkingDirectory = "/mnt/backup/um790pro-home";
      ExecStart = pkgs.writeShellScript "update-photo-link" ''
        UUSIN=$(ls -1dt @home.* 2>/dev/null | head -n 1)
        if [ -n "$UUSIN" ]; then
          ln -sfn "$UUSIN" uusin
        fi
      '';
    };
  };

  # # 6. Ajastin, joka pitää linkin ajan tasalla (15 min välein)
  # systemd.timers.paivita-kuvalinkki = {
  #   wantedBy = [ "timers.target" ];
  #   timerConfig = {
  #     OnCalendar = "*:0/15";
  #     Persistent = true;
  #   };
  # };

  # 6. Ajastin, joka pitää linkin ajan tasalla (2 tunnin välein)
  # 0/2:00: Ajaa palvelun parillisina tasatunteina (00:00, 02:00, 04:00 jne.)
  # • Persistent = true: Jos acer-v3 on ollut pois päältä ajastetun hetken yli, 
  # systemd ajaa päivityksen heti koneen käynnistyttyä.
  # manuaali päivitys: sudo systemctl start paivita-kuvalinkki.service
  systemd.timers.paivita-kuvalinkki = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "0/2:00";
      Persistent = true;
    };
  };


  # 7. NFS-palvelin (rajattu turvallisesti Tailscale-verkon 100.64.0.0/10 IP-avaruuteen)
  services.nfs.server = {
    enable = true;
    exports = ''
      /mnt/backup/um790pro-home 100.64.0.0/10(ro,sync,no_subtree_check,crossmnt,fsid=10)
    '';
  };

  networking.firewall.allowedTCPPorts = [ 22 2049 ];
}


# Kone 1 = um790pro
# Kone 2 = acer-v3
# Kone 3 = nuc8i5
