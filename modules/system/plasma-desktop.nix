{ config, pkgs, ... }: 

{
  # KDE PLASMA 6 TYÖPÖYTÄ JA KIRJAUTUMISRUUTU (NixOS 26.05+)
  services = {
    desktopManager.plasma6.enable = true;
    displayManager.plasma-login-manager.enable = true;
  };

  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
}