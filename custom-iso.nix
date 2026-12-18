{ config, pkgs, lib, ... }:

{
  isoImage.contents = [
    {
      source = ./config/configuration.nix;
      target = "nixos-custom/config/configuration.nix";
    }
    {
      source = ./config/flake.nix;
      target = "nixos-custom/config/flake.nix";
    }
    {
      source = ./config/flake.lock;
      target = "nixos-custom/config/flake.lock";
    }
  ];

  systemd.services.seed-nixos-custom = {
    description = "Seed custom NixOS flake config into /etc/nixos";
    wantedBy = [ "multi-user.target" ];
    after = [ "local-fs.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = pkgs.writeShellScript "seed-nixos-custom" ''
        mkdir -p /etc/nixos/custom
        cp -rn /iso/nixos-custom/* /etc/nixos/custom/ 2>/dev/null || true
      '';
    };
  };
}
