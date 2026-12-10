{ config, pkgs, ... }: {

  # =========================================================================
  # MPV CONFIGURATION (Yhteinen: NUC8i5BEH & UM790 Pro - KDE Plasma 6 Wayland)
  # =========================================================================

  programs.mpv = {
    enable = true;

    config = {
      # Ikkunointi: Koko näyttö mahdollistaa KWinin Direct Scanout -ohituksen
      # fullscreen = "yes";
      window-maximized = "yes";
      border = "no";

      # Intel Iris Plus 655 & AMD Radeon 780M (KDE Wayland + VA-API)
      vo = "gpu";
      gpu-context = "wayland";
      gpu-api = "opengl";
      hwdec = "vaapi"; # Toimii suoraan sekä Intel iHD- että AMD Mesa -ajureilla
      ao = "pipewire";

      # Puskurointi ja ajansiirto RAM-muistissa (n. 10-15 min HD DVB-T2 -tauko)
      cache = "yes";
      demuxer-max-bytes = "1GiB";
      demuxer-max-back-bytes = "250MiB";

      # Automaattinen lomituksenpoisto 1080i/576i DVB-lähetyksille
      deinterlace = "auto";

      # Terävämpi skaalaus (molemmat GPU:t jaksavat tämän helposti)
      scale = "spline36";
      cscale = "spline36";
      dscale = "mitchell";
      dither-depth = "auto";

      # Kevyt tahdistus ilman raskasta interpolointia
      video-sync = "audio";
      interpolation = "no";

      # Tekstitykset ja kielet (DVB + Teksti-TV)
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
      "MBTN_LEFT" = "cycle pause";       # Vasen klikkaus: Tauota / Jatka videota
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
