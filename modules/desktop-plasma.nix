{ config, pkgs, lib, ... }:

{
  services.xserver.enable = true;

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  services.desktopManager.plasma6.enable = true;

  services.displayManager.autoLogin = {
    enable = true;
    user = "hicabi";
  };

  services.xserver.xkb = {
    layout = "tr";
    variant = "";
  };

  console.keyMap = "trq";
  services.printing.enable = false;

  # Gereksiz KDE PIM / Akonadi paketlerini boşaltma
  nixpkgs.overlays = [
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
