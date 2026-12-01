{
  pkgs,
  lib,
  username,
  inputs,
  ...
}:
{
  imports = [
    ./common.nix
    inputs.hazelnut.homeManagerModules.default
  ];
  home.homeDirectory = "/home/${username}";

  home.packages = [
    pkgs.slack
    pkgs.elixir
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    NIXPKGS_ALLOW_INSECURE = "1";
    NIXOS_OZONE_WL = "1";
  };

  programs.hazelnut = {
    enable = true;
    configFile = pkgs.replaceVars ./hazelnut/config.toml {
      move_unique = lib.getExe (pkgs.callPackage ./hazelnut/move-unique.nix { });
    };
  };

  # Scripts
  xdg.configFile."scripts/power-menu.sh".source = ./scripts/power-menu.sh;
  xdg.configFile."scripts/wikis.sh".source = ./scripts/wikis.sh;
  xdg.configFile."scripts/monitors.sh".source = ./scripts/monitors.sh;
  xdg.configFile."scripts/sync-photo.sh".source = ./scripts/sync-photo.sh;
}
