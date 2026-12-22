{ pkgs, ... }:

{
  # Firefox donanım hızlandırma ve RTX 4060 AV1/VA-API ayarları
  programs.firefox = {
    enable = true;
    profiles.default = {
      id = 0;
      isDefault = true;
      settings = {
        "media.hardware-video-decoding.force-enabled" = true;
        "media.ffmpeg.vaapi.enabled" = true;
        "widget.dmabuf.force-enabled" = true;
        "media.av1.enabled" = true;
        "gfx.webrender.all" = true;
      };
    };
  };

  # Google Chrome doğal Wayland ve GPU hızlandırma bayrakları
  programs.google-chrome = {
    enable = true;
    commandLineArgs = [
      "--ozone-platform-hint=auto"
      "--enable-features=WaylandWindowDecorations,VaapiVideoDecodeLinuxGL,VaapiVideoEncoder"
      "--use-gl=angle"
      "--use-angle=vulkan"
      "--ignore-gpu-blocklist"
      "--enable-zero-copy"
    ];
  };
}
