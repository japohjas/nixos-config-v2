{ config, pkgs, ... }:

{
  imports = [
    ./tailscale.nix
  ];
  
  # Automaattinen NFS-liitos Tailscalen yli (vain luku -tilassa)
  # (Huom: Tailscale- ja palomuuriasetukset tuodaan yhteisestä moduulista)
  fileSystems."/mnt/varmuuskopiot" = {
    device = "acer-v3:/srv/nfs/kuvat";
    fsType = "nfs";
    options = [
      "ro"
      "nfsvers=4.2"
      "_netdev"
      "noauto"
      "x-systemd.automount"
      "x-systemd.idle-timeout=600"
      "x-systemd.mount-timeout=10"
      "timeo=14"
      "retrans=2"
    ];
  };
}

# Kone 1 = um790pro
# Kone 2 = acer-v3
# Kone 3 = nuc8i5

# Liitä Kone 3 (nuc8i5): Aja myös nuc8i5-koneella
# sudo nixos-rebuild switch --flake .#nuc8i5
# sudo tailscale up
# ja kirjaudu sisään, niin se ilmestyy samaan tailscale status -listaan.

# Varmista suora Tailscale-yhteys acer-v3:lle
# tailscale ping acer-v3
#
# Avaa kuvakansio (herättää automaattisen NFS-liitoksen)
# ls -la /mnt/varmuuskopiot
#
# Näin lisäät sen digiKamiin (nuc8i5)
#
# 3. Päivitä polku digiKam 9.2.0:ssa:
#	• Asetukset → Määritä digiKam → Kokoelmat → valitse kokoelma → Päivitä polku (Update Path) → valitse /mnt/varmuuskopiot.

