{ config, pkgs, ... }: {

  # =========================================================================
  # MPV CONFIGURATION (Acer Aspire V3-771 / i3-3110M + Plasma 6.8 Wayland)
  # =========================================================================

  programs.mpv = {
    enable = true;

    config = {
      window-maximized = "yes";
      border = "no";

      # Oletuksena rautapurku (pitää CPU-kuorman ja lämmöt alhaisina).
      # Jos tallenteen signaalivirhe aiheuttaa vihreää palikoitumista,
      # paina Ctrl+h vaihtaaksesi kyseisen videon ajaksi ohjelmalliseen purkuun.
      # Cache pienentäminen poistaa vihreän palikoitumisen.
      hwdec = "vaapi-copy";
      # hwdec = "auto-safe";
      # hwdec-codecs = "h264,mpeg2video";
      # vd-lavc-threads = 4;

      # Videoulostulo (Intel HD 4000 OpenGL + Wayland)
      vo = "gpu";
      gpu-context = "wayland";
      gpu-api = "opengl";
      ao = "pipewire";

      # Kevyt puskuri SSD-levylle (ei ruuhkauta HD 4000:n jaettua DDR3-väylää)
      cache = "yes";
      demuxer-max-bytes = "150MiB";
      demuxer-max-back-bytes = "30MiB";

      # Automaattinen lomituksenpoisto 1080i/576i DVB-lähetyksille, päälle d-näppäimellä
      # deinterlace = "auto";
      # deinterlace-field-parity = "auto";

      # Kevyet ja nopeat skaalaimet 1600x900-näytölle
      scale = "bilinear";
      cscale = "bilinear";
      dscale = "bilinear";
      dither-depth = "no";

      # Kevyt tahdistus (säästää CPU-tehoa)
      video-sync = "audio";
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
      "Ctrl+h" = "cycle-values hwdec vaapi-copy no";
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
