{ config, pkgs, ... }:

{
  # 1. Tailscale-verkko
  services.tailscale.enable = true;
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # 2. Automaattinen NFS-liitos Tailscalen yli
  fileSystems."/mnt/varmuuskopiot" = {
    device = "acer-v3:/mnt/backup/um790pro-home";
    fsType = "nfs";
    options = [
      "ro"
      "nfsvers=4.2"
      "_netdev"
      "noauto"
      "x-systemd.automount"
      "x-systemd.after=network-online.target"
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
# ls -la /mnt/varmuuskopiot/uusin/jari/Kuvat
#
# 
# Näin lisäät sen digiKamiin (nuc8i5)
#
# 1. Avaa Asetukset → Määritä digiKam → Kokoelmat (Settings → Configure digiKam → Collections).
# 2. Klikkaa kohdan Kokoelmat verkkojaossa (Collections on Network Shares) alta Lisää kokoelma (Add Collection).
# 3. Valitse polku /mnt/varmuuskopiot/uusin/jari/Kuvat 
#    ja anna kokoelmalle nimi (esim. Valokuvat).
# 4. Varmista Tietokanta (Database) -välilehdeltä, että tietokannan sijainti osoittaa paikalliselle levylle 
#    (esim. /home/jari/.local/share/digikam/), ei /mnt/varmuuskopiot-polkuun.
#
# Estä avainten vanheneminen (suositus): Käy osoitteessa Tailscale Admin Console ja klikkaa jokaisen koneen 
#   kohdalta ... → Disable key expiry, jotta varmuuskopiointi ei katkea automaattisesti 180 päivän kuluttua.
# kone -> Machine settings -> Disable key expiry