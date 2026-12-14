{ config, pkgs, username, ... }:

{
  boot.supportedFilesystems = [ "btrfs" ];

  # Eksplisiittiset Btrfs-optimoinnit kaikille alivolyymeille
  fileSystems = {
    "/".options = [ "subvol=@root" "compress=zstd:1" "noatime" "discard=async" ];
    "/home".options = [ "subvol=@home" "compress=zstd:1" "noatime" "discard=async" ];
    "/nix".options = [ "subvol=@nix" "compress=zstd:1" "noatime" "discard=async" ];
    "/var/log" = {
      options = [ "subvol=@var_log" "compress=zstd:1" "noatime" "discard=async" ];
      neededForBoot = true;
    };
    "/snapshots".options = [ "subvol=@snapshots" "compress=zstd:1" "noatime" "discard=async" ];
    "/btr_pool".options = [ "subvolid=5" "compress=zstd:1" "noatime" "discard=async" ];
  };

  # Automaattiset kansiorakenteet, nocow-asetukset ja hiekkalaatikon oikeudet
  # Tvheadend määritykset ovat jo valmiiksi tvheadend.nix tiedostossa
  systemd.tmpfiles.rules = [
    # "v /home/${username}/.config/tvheadend 0775 ${username} users - -"

    # Tvheadend-tallenteet (Alavolyymi + NOCOW-varmistus)
    # "v /home/${username}/Lataukset/tvheadend-tallenteet 0775 ${username} users - -"
    # "h /home/${username}/Lataukset/tvheadend-tallenteet - - - - +C"

    # DigiKam-tietokanta (Alavolyymi + NOCOW-varmistus) - tänne digikam tietokanta
    # Digikam piilotiedostot näkyviin hiiren oikealla ja valitaan "Näytä piilotetut tiedostot"
    "v /home/${username}/.local/share/digikam 0775 ${username} users - -"
    "h /home/${username}/.local/share/digikam - - - - +C"

    # Video Downloader (Alavolyymi + NOCOW-varmistus) - tänne VideoDownloaderin lataukset
    # 1. Luodaan btrfs-alavolyymi automaattisesti, jos sitä ei vielä ole
    "v /home/${username}/Lataukset/VideoDownloader 0775 ${username} users - -"

    # 2. Asetetaan +C (nocow) -attribuutti
    "h /home/${username}/Lataukset/VideoDownloader - - - - +C"
  ];

    # BTRFS AUTOMAATTINEN YLLÄPITO ---
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    # Koska juuri (/) on osion pääjuuri, tämän tarkistaminen
    # käy läpi koko fyysisen levyn ja kaikki sen alilevyt (kuten home ja nix).
    fileSystems = [ "/" ];
  };
  
  # Disk trim (SSD) -automaattinen ajo + discard=async filesystem-asetuksissa
  services.fstrim.enable = true;

  # Siivousautomaatio
  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "weekly"; # Ajetaan kerran viikossa
    persistent = true;
    options = "--delete-older-than 7d";
    randomizedDelaySec = "30min";
  };

  # fwupd on Linuxin taustapalvelu, joka hallinnoi laitteiston (kuten BIOSin/UEFIn, telakoiden, SSD-levyjen tai oheislaitteiden) 
  # laiteohjelmistopäivityksiä (LVFS-palvelun kautta).
  services.fwupd.enable = true;
  systemd.timers.fwupd-refresh = {
    timerConfig = {
    OnCalendar = [ "" "weekly" ];
    };
  };
}
