{ config, pkgs, ... }: {

  # =========================================================================
  # MPV CONFIGURATION (Home Manager - NUC8i5BEH + KDE Plasma 6 Wayland)
  # =========================================================================

  programs.mpv = {
    enable = true;

    config = {
      # Ikkunointi: Koko näyttö mahdollistaa KWinin Direct Scanout -ohituksen
      # fullscreen = "yes";
      window-maximized = "yes";
      border = "no";

      # Intel Iris Plus 655 & KDE Wayland -optimointi
      vo = "gpu";
      gpu-context = "wayland";
      gpu-api = "opengl";
      hwdec = "vaapi"; # Pakottaa suoran -rautapurun
      ao = "pipewire";

      # Puskurointi ja RAM-suorituskyky (.ts- ja DVB-tallenteille)
      cache = "yes";
      demuxer-max-bytes = "150MiB";
      demuxer-max-back-bytes = "50MiB";

      # Automaattinen lomituksenpoisto 1080i/576i DVB-lähetyksille
      deinterlace = "auto";

      # Kevyet ja nopeat skaalaimet (vaihtoehtona: scale = "spline36")
      scale = "bilinear";
      cscale = "bilinear";
      dscale = "bilinear";
      dither-depth = "auto";

      # Kevyt tahdistus ilman raskasta interpolointia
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
