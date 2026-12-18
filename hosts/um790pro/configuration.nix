{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./btrfs-boot-uefi.nix
    ../../modules/system/zram-tmp.nix
    ../../modules/system/pctv-firmware.nix
    ../../modules/system/plasma-desktop.nix
    ../../modules/btrfs/btrfs-options.nix
    ../../modules/btrfs/tvheadend-btrfs.nix
    # ../../modules/btrfs/btrbk-paikallinen.nix
    # ../../modules/btrfs/btrbk-usb.nix
    ../../modules/avahi-jako/tailscale.nix
    ../../modules/avahi-jako/um790pro.nix  # tailscale + snapshots
  ];

  system.stateVersion = "26.11";
}
