{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./btrfs-boot-uefi.nix
    ../../modules/system/zram-tmp.nix
    ../../modules/system/pctv-firmware.nix
    ../../modules/btrfs/btrfs.nix
    ../../modules/btrfs/tvheadend-btrfs.nix
    ../../modules/btrfs/btrbk-paikallinen.nix
    ../../modules/btrfs/btrbk-usb.nix
    ../../modules/system/garbage-collection.nix
    ../../modules/system/plasma-desktop.nix
  ];

  system.stateVersion = "26.11";
}
