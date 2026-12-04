{ config, pkgs, ... }: {

  # =========================================================================
  # MPV CONFIGURATION (Minisforum UM790 Pro / Radeon 780M + COSMIC Wayland)
  # =========================================================================

  programs.mpv = {
    enable = true;

    config = {
      # Ikkunointi: Annetaan COSMIC-työpöydän (tiling/floating) hallita ikkunaa
      # Käytä fullscreen = "yes", jos haluat videon avautuvan aina koko näytölle
      border = "no";
      keep-open = "yes";

      # AMD Radeon 780M (RDNA3) + Vulkan + COSMIC Wayland -optimointi
      vo = "gpu-next";
      gpu-context = "waylandvk";
      gpu-api = "vulkan";
      hwdec = "vaapi"; # Tukee H.264, HEVC, VP9 ja AV1 -rautapurkua
      ao = "pipewire";

      # Korkealaatuiset skaalaimet (Radeon 780M jaksaa nämä kevyesti)
      scale = "ewa_lanczossharp";
      cscale = "ewa_lanczossharp";
      dscale = "mitchell";
      correct-downscaling = "yes";
      linear-downscaling = "yes";
      sigmoid-upscaling = "yes";
      dither-depth = "auto";

      # Puskurointi ja RAM-suorituskyky (.ts-, DVB- ja 4K-tallenteille)
      cache = "yes";
      demuxer-max-bytes = "300MiB";
      demuxer-max-back-bytes = "75MiB";

      # Automaattinen lomituksenpoisto 1080i/576i DVB-lähetyksille
      deinterlace = "auto";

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
