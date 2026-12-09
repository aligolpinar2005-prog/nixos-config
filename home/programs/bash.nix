{ config, pkgs, lib, ... }:

{
  programs.bash = {
    enable = true;
    initExtra = ''
      fastfetch
    '';
    shellAliases = {
      ll = "ls -la";
      nixos-apply = "cd /etc/nixos && sudo nixos-rebuild switch --flake .#nixos";
      nixos-update = "cd /etc/nixos && nix flake update && sudo nixos-rebuild switch --flake .#nixos";
      nixos-push = "cd /etc/nixos && git add . && git commit -m 'NixOS guncelleme' && git push";
      nixos-clean = "sudo nix-collect-garbage --delete-older-than 7d";
    };
  };
}
