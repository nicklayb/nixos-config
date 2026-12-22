{
  config,
  lib,
  pkgs,
  username,
  ...
}:
{
  options = {
    mods.waybar = {
      enable = lib.mkEnableOption "Enables Waybar";
      theme = lib.mkOption {
        description = "Theme to apply";
        default = "pastel";
        type = lib.types.str;
      };
    };
  };
  config = lib.mkIf config.mods.waybar.enable {
    environment.systemPackages = [
      pkgs.libappindicator
    ];

    home-manager.users.${username} = {
      catppuccin.waybar.enable = false;
      programs.waybar = {
        enable = true;
        package = pkgs.waybar;
        style = ./${config.mods.waybar.theme}.css;
      };
      xdg.configFile."waybar/config".source = ./config.json;
      xdg.configFile."waybar/mocha.css".source = ./mocha.css;
      xdg.configFile."waybar/nixos.svg".source = ./nixos.svg;
      xdg.configFile."waybar/sleep-inhibitor.sh".source = ./sleep-inhibitor.sh;
    };
  };
}
