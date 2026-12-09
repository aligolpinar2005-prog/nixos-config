{ config, pkgs, lib, ... }:

{
  nixpkgs.overlays = [
    # 1. Google Chrome Wayland ve Vulkan Donanım Hızlandırma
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

    # 2. Gereksiz KDE PIM / Akonadi paketlerini boşaltma
    (final: prev:
      let
        pimPackages = [
          "akonadi" "akonadi-calendar" "akonadi-contacts" "akonadi-import-wizard"
          "akonadi-mime" "akonadi-notes" "akonadi-search" "akonadiconsole"
          "akregator" "grantlee-editor" "itinerary" "kaddressbook" "kalarm"
          "kdepim-addons" "kdepim-runtime" "kleopatra" "kmail"
          "kmail-account-wizard" "kontact" "korganizer" "ktnef"
          "mbox-importer" "merkuro" "pim-data-exporter" "pim-sieve-editor"
          "zanshin"
        ];
      in
      {
        kdePackages = prev.kdePackages.overrideScope (kfinal: kprev:
          prev.lib.genAttrs pimPackages (_: prev.emptyDirectory)
        );
      })
  ];
}
