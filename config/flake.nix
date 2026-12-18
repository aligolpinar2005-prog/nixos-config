{
  description = "Tek Dosya NixOS Flake + Home Manager Yapılandırması (Unstable)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # CachyOS Zen 4 Kernel ve NVIDIA uyumlu modüller için Chaotic-Nyx deposu
    # İkili önbellek (cache) eşleşmesi için nixpkgs.follows bilerek eklenmemiştir.
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    chaotic,
    ...
  } @ inputs: let
    system = "x86_64-linux";
  in {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {inherit inputs;};
      modules = [
        ./configuration.nix
        chaotic.nixosModules.default

        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "backup";
            extraSpecialArgs = {inherit inputs;};

            users.hicabi = {pkgs, ...}: {
              home = {
                username = "hicabi";
                homeDirectory = "/home/hicabi";
                stateVersion = "26.11";

                packages = with pkgs; [
                  # vscode
                ];
              };

              programs.home-manager.enable = true;
            };
          };
        }
      ];
    };

    nixosConfigurations.iso = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {inherit inputs;};
      modules = [
        "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-graphical-calamares.nix"
        ./custom-iso.nix
      ];
    };

    packages.${system} = {
      default = self.nixosConfigurations.nixos.config.system.build.toplevel;
      iso = self.nixosConfigurations.iso.config.system.build.isoImage;
    };
  };
}

