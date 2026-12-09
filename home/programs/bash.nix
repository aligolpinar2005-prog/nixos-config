{ config, pkgs, lib, ... }:

{
  programs.bash = {
    enable = true;
    initExtra = ''
      fastfetch
    '';
    shellAliases = {
      ll = "ls -la";
      nixos-apply = "cd /etc/nixos && sudo git add . && sudo nixos-rebuild switch --flake .#nixos";
      nixos-update = "cd /etc/nixos && sudo nix flake update && sudo git add . && sudo nixos-rebuild switch --flake .#nixos";
      nixos-push = "cd /etc/nixos && sudo git add . && sudo git commit -m 'NixOS guncelleme' && sudo git push";
      nixos-clean = "sudo nix-collect-garbage --delete-older-than 7d";
    };
  };
}
