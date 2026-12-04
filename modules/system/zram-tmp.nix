{ config, pkgs, ... }: {

  # Määritetään zram 75 % kokoon fyysisestä RAM-muistista (24 Gt / 32 Gt)
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    priority = 100; # NixOS oletus on 5
    memoryPercent = 75;
  };

  # Kernelin muistinhallinnan optimointi zramille
  boot.kernel.sysctl = {
    # Suositaan nopeaa zram-swappia (alue 0-200, oletus 60)
    "vm.swappiness" = 180;

    # Estetään ennenaikainen muistin vapautus (oletus 15000)
    "vm.watermark_boost_factor" = 0;

    # Herätetään kswapd taustalla, kun vapaa muisti laskee alle 1,25 %:iin (125 / 10000)
    "vm.watermark_scale_factor" = 125;

    # Poistetaan swapin ennakkoluku käytöstä matalan viiveen zramilla (2^0 = 1 sivu)
    "vm.page-cluster" = 0;
  };

  # /tmp RAM-muistiin (enintään 24 Gt, kuluttaa muistia vain käytön mukaan)
  boot.tmp = {
    useTmpfs = true;
    tmpfsSize = "75%";
  };
}
