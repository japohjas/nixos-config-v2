{ config, pkgs, lib, username, hostname, ... }:

{

  # Käynnistyslataimen asetukset (UEFI / Limine)
  boot.loader = {
    efi.canTouchEfiVariables = true;
    systemd-boot.enable = lib.mkForce false;

    limine = {
      enable = true;
      efiSupport = true;
      maxGenerations = 10;
      secureBoot.enable = true;
    };
  };

  boot.supportedFilesystems = [ "btrfs" ];

  # Eksplisiittiset Btrfs-liitosasetukset kaikille alivolyymeille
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

  # Muistin- ja /tmp-hallinta (32 GiB RAM)
  boot.tmp = {
    useTmpfs = true;
    tmpfsSize = "50%";
  };

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  boot.kernel.sysctl = {
    "vm.swappiness" = 10;
  };

  hardware.bluetooth.enable = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
  nix.settings.auto-optimise-store = true;

  networking.hostName = hostname;

  # AIKAVYÖHYKE, KIELI JA NÄPPÄIMISTÖ
  time.timeZone = "Europe/Helsinki";
  i18n.defaultLocale = "fi_FI.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fi_FI.UTF-8";
    LC_IDENTIFICATION = "fi_FI.UTF-8";
    LC_MEASUREMENT = "fi_FI.UTF-8";
    LC_MONETARY = "fi_FI.UTF-8";
    LC_NAME = "fi_FI.UTF-8";
    LC_NUMERIC = "fi_FI.UTF-8";
    LC_PAPER = "fi_FI.UTF-8";
    LC_TELEPHONE = "fi_FI.UTF-8";
    LC_TIME = "fi_FI.UTF-8";
  };

  console = {
    font = "Lat2-Terminus16";
    keyMap = "fi";
  };

  services.xserver.xkb = {
    layout = "fi";
    variant = "";
  };

  # KDE PLASMA 6 TYÖPÖYTÄ JA KIRJAUTUMISRUUTU (NixOS 26.05+)
  services = {
    desktopManager.plasma6.enable = true;
    displayManager.plasma-login-manager.enable = true;
  };

  # ÄÄNET (PipeWire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # FIREFOX (RAM-välimuisti + Intel VA-API)
  programs.firefox = {
    enable = true;
    preferences = {
      # Välimuisti RAM-muistiin
      "browser.cache.disk.enable" = false;
      "browser.cache.memory.enable" = true;
      "browser.cache.memory.capacity" = 1048576; # 1 GiB

      # Intel VA-API -laitteistokiihdytys
      "media.ffmpeg.vaapi.enabled" = true;
      "media.hardware-video-decoding.force-enabled" = true;
      "media.rdd-ffmpeg.enabled" = true;
      "gfx.webrender.all" = true;
    };
  };

  # CHROMIUM (Widevine DRM + Intel VA-API + välimuisti /tmp-levylle)
  programs.chromium = {
    enable = true;
    extraOpts = {
      "DiskCacheSize" = 104857600; # 100 MiB
    };
  };

  # Koko Firefox-, Chromium- ja Vivaldi-profiilit RAM-muistiin (Profile-sync-daemon)
  services.psd = {
    enable = true;
    resyncTimer = "1h";
  };

  services.fwupd.enable = true;
  services.flatpak.enable = true;

  # Salli epävapaat paketit (tarvitaan mm. Vivaldille ja Widevinelle) ja Flakes-ominaisuus
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    btrfs-progs
    exfatprogs
    libva-utils # vainfo-komento VA-API-tarkistukseen
    kdePackages.kwallet
    kdePackages.kwallet-pam
    kdePackages.kwalletmanager
    kdePackages.kalk
    sbctl       # secureBoot
    e2fsprogs   # lsattr -d /Lataukset/tvheadend-tallenteet (No-Cow)
    (chromium.override {
      enableWideVine = true;
      commandLineArgs = [
        "--enable-features=VaapiVideoDecodeLinuxGL,VaapiVideoDecoder,UseOzonePlatform"
        "--ozone-platform=wayland"
        "--ignore-gpu-blocklist"
        "--disk-cache-dir=/tmp/chromium-cache"
      ];
    })
    (vivaldi.override {
      proprietaryCodecs = true;
      enableWidevine = true;
      commandLineArgs = [
        "--enable-features=VaapiVideoDecodeLinuxGL,VaapiVideoDecoder,UseOzonePlatform"
        "--ozone-platform=wayland"
        "--ignore-gpu-blocklist"
        "--disk-cache-dir=/tmp/vivaldi-cache"
      ];
    })
  ];

  # LAN & WLAN VERKKOASETUKSET (Intel Wireless-AC 9560 & I219-V)
  networking.networkmanager.enable = true;

  # OMAN KÄYTTÄJÄN LUONTI
  users.users."${username}" = {
    isNormalUser = true;
    description = "Käyttäjä ${username} koneella ${hostname}";
    extraGroups = [ "networkmanager" "wheel" "video" ];
  };

  # Wayland & Intel VA-API ympäristömuuttujat
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    # LIBVA_DRIVER_NAME = "iHD";  # hw flakesta
  };
}
