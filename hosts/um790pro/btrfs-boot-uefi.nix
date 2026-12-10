{ pkgs, lib, username, hostname, ... }:

{
  # Käynnistyslataimen asetukset (UEFI / Limine)
  boot.loader = {
    efi.canTouchEfiVariables = true;
    systemd-boot.enable = lib.mkForce false;

    limine = {
      enable = true;
      efiSupport = true;
      maxGenerations = 10;

      extraEntries = ''
        /Windows 11 Secureboot
          protocol: efi
          path: uuid(0d925d53-2327-4b29-bbe6-6b9f704da461):/EFI/Microsoft/Boot/bootmgfw.efi
      '';
    };
  };

  boot.supportedFilesystems = [ "btrfs" ];
  boot.kernelPackages = pkgs.linuxPackages_latest;
  # boot.kernelParams = [ "amd_pstate=active" ];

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

  # Hoitaa Wayland-tuen Chromiumille, Vivaldille ja Electron-sovelluksille
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  networking.hostName = hostname;

  # KÄYTTÄJÄTILI
  users.users."${username}" = {
    isNormalUser = true;
    description = "Käyttäjä ${username} koneella ${hostname}";
    extraGroups = [ "networkmanager" "wheel" "video" ];
  };
 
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

  # ÄÄNET (PipeWire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # FIREFOX (RAM-välimuisti + AMD VA-API -laitteistokiihdytys)
  programs.firefox = {
    enable = true;
    preferences = {
      # Välimuisti RAM-muistiin (säästää NVMe-levyä)
      "browser.cache.disk.enable" = false;
      "browser.cache.memory.enable" = true;
      "browser.cache.memory.capacity" = 1048576; # 1 GiB

      # AMD Radeon 780M VA-API -laitteistokiihdytys (Wayland)
      "media.hardware-video-decoding.force-enabled" = true;
    };
  };

  # CHROMIUM (Widevine DRM + AMD VA-API + Wayland + /tmp-välimuisti)
  programs.chromium = {
    enable = true;
    extraOpts = {
      "DiskCacheSize" = 104857600; # 100 MiB
    };
  };

  # SELAINTEN PROFIILIT RAM-MUISTIIN (Firefox, Chromium, Vivaldi)
  services.psd = {
    enable = true;
    resyncTimer = "1h";
  };

  # LAITEOHJELMISTOPÄIVITYKSET
  services.fwupd.enable = true;
  services.flatpak.enable = true;
  # services.power-profiles-daemon.enable = true;

  # Salli epävapaat paketit ja Flakes-ominaisuus
  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    btrfs-progs
    exfatprogs
    libva-utils
    radeontop
    sbctl       # secureBoot
    e2fsprogs   # lsattr -d /Lataukset/tvheadend-tallenteet (No-Cow)
    kdePackages.kalk
    kdePackages.partitionmanager
    (chromium.override {
      enableWideVine = true;
      commandLineArgs = [
        "--enable-features=AcceleratedVideoEncoder"
        "--disable-features=WaylandWpColorManagerV1"  # korjaa värit Chromiumissa (plasma Wayland)
        "--disk-cache-dir=/tmp/chromium-cache"
      ];
    })
    (vivaldi.override {
      proprietaryCodecs = true;
      enableWidevine = true;
      commandLineArgs = [
        "--enable-features=AcceleratedVideoEncoder"
        "--disable-features=WaylandWpColorManagerV1"  # korjaa värit Chromiumissa (plasma Wayland)
        "--disk-cache-dir=/tmp/vivaldi-cache"
      ];
    })
  ];
}
