{ config, pkgs, ... }: {

  # =========================================================================
  # MPV CONFIGURATION (Acer Aspire V3-771 / HD Graphics 4000 + Plasma 6.8)
  # =========================================================================

  programs.mpv = {
    enable = true;

    config = {
      # Koko näyttö sallii Plasma 6.8 KWinin Direct Scanout -ohituksen (poistaa repeilyn)
      fullscreen = "yes";
      border = "no";
      keep-open = "yes";

      # Intel HD Graphics 4000 (Ivy Bridge / Mesa crocus) + Wayland
      vo = "gpu";
      gpu-context = "wayland";
      gpu-api = "opengl";

      # vaapi-copy estää vihreän kuvan; rautapurku vain tuetuille koodekeille
      hwdec = "vaapi-copy";
      hwdec-codecs = "h264,mpeg2video";
      ao = "pipewire";

      # Puskurointi ja RAM-suorituskyky (16 GiB RAM mahdollistaa reilun puskurin)
      cache = "yes";
      demuxer-max-bytes = "250MiB";
      demuxer-max-back-bytes = "50MiB";

      # Lomituksenpoisto 1080i/576i DVB-tallenteille (toimii vakaasti vaapi-copy-tilassa)
      deinterlace = "auto";

      # Kevyet skaalaimet 1600x900-näytölle (ei kuormita HD 4000 -piiriä)
      scale = "bilinear";
      cscale = "bilinear";
      dscale = "bilinear";
      dither-depth = "no";

      # Tahdistus 60 Hz -paneelille ilman raskasta interpolointia
      video-sync = "display-resample";
      interpolation = "no";

      # Tekstitykset ja kielet
      sub-auto = "all";
      sub-font = "sans-serif";
      sub-font-size = "44";
      sub-border-size = "2";
      sub-color = "#FFFFFFFF";
      sub-border-color = "#FF000000";

      slang = "fin,fi,eng,en,swe,sv";
      alang = "fin,fi,eng,en,swe,sv";

      # DVB- ja tallennusyhteensopivuus
      save-position-on-quit = "yes";
      hr-seek = "yes";
      sub-clear-on-seek = "yes";
      dvbin-timeout = "10";
    };

    bindings = {
      "MBTN_MID" = "set speed 1.0";
      "WHEEL_UP" = "add speed +0.1";
      "WHEEL_DOWN" = "add speed -0.1";
      "RIGHT" = "seek 5";
      "LEFT" = "seek -5";
      "UP" = "add volume 5";
      "DOWN" = "add volume -5";
      "Shift+RIGHT" = "seek 60";
      "Shift+LEFT" = "seek -60";
      "z" = "add sub-delay -0.1";
      "x" = "add sub-delay +0.1";
      "Ctrl+8" = "add audio-delay 0.1";
      "Ctrl+9" = "add audio-delay -0.1";
      "[" = "multiply speed 1/1.1";
      "]" = "multiply speed 1.1";
      "BS" = "set speed 1.0";
      "j" = "cycle sub";
      "J" = "cycle sub down";
      "#" = "cycle audio";
      "s" = "screenshot video";
    };
  };
}
