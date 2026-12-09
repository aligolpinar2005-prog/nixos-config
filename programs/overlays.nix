{ config, pkgs, lib, ... }:

{
  nixpkgs.overlays = [
    (final: prev: {
      google-chrome = prev.google-chrome.override {
        commandLineArgs = [
          "--ozone-platform-hint=auto"
          "--enable-features=VaapiVideoDecodeLinuxGL"
          "--use-gl=angle"
          "--use-angle=vulkan"
        ];
      };
    })
  ];
}
