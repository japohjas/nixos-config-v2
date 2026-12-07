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
  };

  # INTEL IVY BRIDGE (i3-3110M / HD Graphics 4000) LAITTEISTOKIIHDYTYS
  hardware.cpu.intel.updateMicrocode = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-vaapi-driver # Klassinen i965-ajuri (Ivy Bridge ei tue uudempaa intel-media-driveria)
      libvdpau-va-gl
    ];
  };

  environment.sessionVariables = {
    # NIXOS_OZONE_WL = "1";
    LIBVA_DRIVER_NAME = "i965";
  };

  hardware.bluetooth.enable = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  nix.settings = {
    auto-optimise-store = true;
    experimental-features = [ "nix-command" "flakes" ];
  };

  networking.hostName = hostname;
  networking.networkmanager.enable = true;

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

  # KDE PLASMA 6 TYÖPÖYTÄ JA PLASMA LOGIN MANAGER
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

  # FIREFOX (RAM-välimuisti + Ivy Bridge H.264 VA-API)
  programs.firefox = {
    enable = true;
    preferences = {
      "browser.cache.disk.enable" = false;
      "browser.cache.memory.enable" = true;
      "browser.cache.memory.capacity" = 524288; # 512 MiB
      "media.ffmpeg.vaapi.enabled" = true;
      "media.hardware-video-decoding.enabled" = true;
      "media.hardware-video-decoding.force-enabled" = true;
      "gfx.webrender.all" = true;
      # Estä VP9 ja AV1, jotta YouTube ym. tarjoavat kevyttä H.264-videota (ainoa jota HD 4000 purkaa rautatasolla)
      "media.mediasource.vp9.enabled" = false;
      "media.av1.enabled" = false;
    };
  };

  # CHROMIUM (Widevine DRM + VA-API + Wayland + /tmp-välimuisti)
  programs.chromium = {
    enable = true;
    package = pkgs.chromium.override {
      enableWideVine = true;
      commandLineArgs = [
        "--ozone-platform=wayland"
        "--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecoder"
        "--disable-features=Vulkan" # Erittäin hyvä Ivy Bridgelle (HD 4000 tukee Vulkan 1.0:aa vain puutteellisesti)
        "--ignore-gpu-blocklist"
        "--disk-cache-dir=/tmp/chromium-cache"
      ];
    };
    extraOpts = {
      "DiskCacheSize" = 104857600; # 100 MiB
    };
  };

  # Koko Firefox-, Chromium- ja Vivaldi-profiilit RAM-muistiin
  services.psd = {
    enable = true;
    resyncTimer = "1h";
  };

  services.fwupd.enable = true;
  nixpkgs.config.allowUnfree = true;

  # KÄYTTÄJÄTILI
  users.users.helmi = {
    isNormalUser = true;
    description = "Käyttäjä ${username} koneella ${hostname}";
    extraGroups = [ "networkmanager" "wheel" "video" ];
  };

 environment.systemPackages = with pkgs; [
    git
    vim
    wget
    btrfs-progs
    exfatprogs
    libva-utils
    intel-gpu-tools
    kdePackages.kalk
    sbctl
    e2fsprogs
    (vivaldi.override {
      proprietaryCodecs = true;
      enableWidevine = true;
      commandLineArgs = [
        "--ozone-platform=wayland"
        "--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecoder"
        "--disable-features=Vulkan"
        "--ignore-gpu-blocklist"
        "--disk-cache-dir=/tmp/vivaldi-cache"
      ];
    })
  ];
}
