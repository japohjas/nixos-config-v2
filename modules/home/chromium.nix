{ config, pkgs, ... }: {

  programs.chromium = {
    enable = true;

    package = pkgs.chromium.override {
      enableWideVine = true;
    };

    # extensions = [
      # "ddkjiahejlhfcafbddmgiahcphecmpfh" # uBlock Origin Lite
      # "omkfmpieigblcllmkgbflkikinpkodlk" # enhanced-h264ify (Estä VAIN AV1)
    # ];

    commandLineArgs = [
      # Valitsee Waylandin automaattisesti sekä Plasmassa että COSMICissa
      "--ozone-platform-hint=auto"

      # Laitteistokiihdytys ja nollakopiointi Intel GPU:lle
      "--ignore-gpu-blocklist"
      "--enable-gpu-rasterization"
      "--enable-zero-copy"

      # Aktivoidaan Linux-rautakiihdytys (VP9, H.264) ja WebRTC PipeWire -tuki
      "--enable-features=VaapiVideoDecoder,VaapiIgnoreDriverChecks,AcceleratedVideoDecodeLinuxGL,WebRTCPipeWireCapturer,CanvasOopRasterization"

      # Toimii sekä COSMICissa (gnome-keyring) että Plasmassa (kun Secret Service / KWallet-integraatio on päällä)
      "--password-store=gnome-libsecret"
    ];
  };
}
