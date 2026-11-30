{ pkgs, ... }:

let
  btrfsOptions = [ "compress=zstd:1" "noatime" "discard=async" ];
in
{
  # Salli epävapaat paketit (esim. ajurit, koodekit, suljetut ohjelmat)
  nixpkgs.config.allowUnfree = true;
  hardware.enableRedistributableFirmware = true;

  # Käynnistyslataimen asetukset (UEFI / systemd-boot)
  # boot.supportedFilesystems = [ "btrfs" ];
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;
  # boot.kernelPackages = pkgs.linuxPackages_latest;
  # boot.loader.systemd-boot.configurationLimit = 10;

  boot.loader = {
    efi.canTouchEfiVariables = true;

    # Disable previous bootloaders if enabled
    # grub.enable = false;
    # systemd-boot.enable = false;

    limine = {
      enable = true;
      maxGenerations = 10; # Prevents your FAT32 /boot partition from running out of space
      # secureBoot.enable = true;
      # enrollConfig = true; # Embeds config checksum into Limine binary to prevent tampering
    };
  };
  # sudo rm -rf /boot/EFI/systemd /boot/EFI/Linux /boot/EFI/nixos

  boot.supportedFilesystems = [ "btrfs" ];
  # boot.kernelPackages = pkgs.linuxPackages_latest;

  # USB- ja PCIe-virransäästön esto
  boot.kernelParams = [
    "usbcore.autosuspend=-1"
    "pcie_aspm=off"
  ];

  # Liitetään Btrfs-suorituskykyoptiot automaattisesti
  fileSystems."/".options = btrfsOptions;
  fileSystems."/home".options = btrfsOptions;
  fileSystems."/nix".options = btrfsOptions;
  # fileSystems."/var/log".options = btrfsOptions;
  fileSystems."/var/log" = {
    options = btrfsOptions;
    neededForBoot = true;
  };
  fileSystems."/snapshots".options = btrfsOptions;
  fileSystems."/btr_pool".options = btrfsOptions;

  # networking.hostName = "nixos-kone";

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

  # KDE PLASMA 6 TYÖPÖYTÄ JA KIRJAUTUMISRUUTU (SDDM)
  # services.xserver.enable = true;
  # services.displayManager.sddm.enable = true;
  services.displayManager.plasma-login-manager.enable = true;
  # services.displayManager.sddm.wayland.enable = true;
  services.desktopManager.plasma6.enable = true;

  # ÄÄNET (PipeWire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # PERUSOHJELMAT JA LAITEOHJELMISTOPÄIVITYKSET
  # programs.firefox.enable = true;
  services.fwupd.enable = true;

  environment.systemPackages = with pkgs; [
    # git
    vim
    wget
    sbctl
    btrfs-progs
    kdePackages.kalk
  ];

  # LAN & WLAN VERKKOASETUKSET
  networking.networkmanager.enable = true;

  # OMAN KÄYTTÄJÄN LUONTI (Salasana asetetaan käsin nixos-enterillä)
  # users.users."paivi" = {
  #   isNormalUser = true;
  #   description = "paivi";
  #   extraGroups = [ "networkmanager" "wheel" "video" ];
  # };

  # Järjestelmänlaajuiset ympäristömuuttujat Waylandille
  # QT_QPA_PLATFORM = "wayland;xcb";
  environment.sessionVariables = {
    MOZ_ENABLE_WAYLAND = "1";
    NIXOS_OZONE_WL = "1";
    GDK_BACKEND = "wayland";
    QT_QPA_PLATFORM = "wayland";
  };
}
