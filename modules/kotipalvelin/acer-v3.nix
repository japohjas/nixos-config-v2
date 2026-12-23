{ config, pkgs, ... }:

{
  imports = [
    ./tailscale.nix
  ];

  # 1. Sisäinen Samsung SSD 1 Tt (btrfs) varmuuskopioille
  # UUID: b26e4416-2db7-40c5-b0b8-49058ea3f175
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

  # 2. SSH-palvelin
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
    };
  };

  environment.systemPackages = with pkgs; [ btrbk btrfs-progs ];

  # 3. Rajattu käyttäjä btrbk-vastaanotolle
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

  # 4. Varmista hakemistojen olemassaolo ja käyttöoikeudet
  systemd.tmpfiles.rules = [
    "d /mnt/backup/um790pro-home 0755 btrbk btrbk -"
    "d /srv/nfs/kuvat 0755 root root -"
    "z /mnt/backup 0755 root root -"
  ];

  # 5. Palvelu, joka liittää uusimman snapshotin Kuvat-kansion ja päivittää NFS-jaon
  systemd.services.paivita-kuvalinkki = {
    description = "Liita uusimman snapshotin Kuvat-kansio NFS-jakoon";
    wantedBy = [ "multi-user.target" ];
    before = [ "nfs-server.service" ];
    unitConfig = {
      RequiresMountsFor = [ "/mnt/backup" ];
      ConditionPathExists = "/mnt/backup/um790pro-home";
    };
    serviceConfig = {
      Type = "oneshot";
      ExecStart = pkgs.writeShellScript "update-photo-bind" ''
        UUSIN=$(ls -1dt /mnt/backup/um790pro-home/@home.* 2>/dev/null | head -n 1)
        KOHDE="/srv/nfs/kuvat"
        if [ -n "$UUSIN" ] && [ -d "$UUSIN/jari/Kuvat" ]; then
          ${pkgs.util-linux}/bin/umount -l "$KOHDE" 2>/dev/null || true
          ${pkgs.util-linux}/bin/mount --bind -o ro "$UUSIN/jari/Kuvat" "$KOHDE"
          ${pkgs.nfs-utils}/bin/exportfs -ra 2>/dev/null || true
        fi
      '';
    };
  };

  # 6. Ajastin, joka pitää liitoksen ajan tasalla (kerran päivässä klo 00.15)
  # sudo systemctl start paivita-kuvalinkki.service, suorita päivitys heti
  # journalctl -u paivita-kuvalinkki.service -n 20, tarkista lokit
  systemd.timers.paivita-kuvalinkki = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "00:15";
      Persistent = true;
    };
  };

  # 7. NFS-palvelin, joka jakaa VAIN /srv/nfs/kuvat-kansion Tailscale-verkkoon
  services.nfs.server = {
    enable = true;
    exports = ''
      /srv/nfs/kuvat 100.64.0.0/10(ro,sync,no_subtree_check,crossmnt,fsid=10)
    '';
  };

  # 8. Estä Wi-Fi-kortin virransäästötila, jotta yhteys ei jumiudu lepotilassa
  networking.networkmanager.wifi.powersave = false;
}

# acer-v3-koneen NFS-jaon tarkistus:
# ls -la /srv/nfs/kuvat
