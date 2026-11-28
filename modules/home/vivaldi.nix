{ config, pkgs, ... }: {

  home.packages = with pkgs; [
    (vivaldi.override {
      commandLineArgs = [
        "--ozone-platform-hint=auto"
        "--ignore-gpu-blocklist"
        "--enable-gpu-rasterization"
        "--enable-zero-copy"
        "--enable-features=VaapiVideoDecoder,VaapiIgnoreDriverChecks,AcceleratedVideoDecodeLinuxGL,WebRTCPipeWireCapturer,CanvasOopRasterization"
        "--password-store=gnome-libsecret"
      ];
    })
  ];
}
