{
  pkgs,
  mainUser,
  username,
  hostname,
  inputs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  bundles.music.enable = true;

  home-manager.users.${username} = {
    astronvim.features.copilot = false;
  };

  mods = {
    _1password.enable = true;
    alacritty.enable = true;
    blender.enable = true;
    bluetooth = {
      enable = true;
      settings = {
        General = {
          Privacy = "device";
          JustWorksRepairing = "always";
          Class = "0x000100";
          FastConnectable = "true";
        };
      };
    };
    docker.enable = true;
    deluge.enable = true;
    gimp.enable = true;
    hyprland = {
      enable = true;
      monitor = [
        # ASUS
        {
          output = "DP-1";
          mode = "2560x1440@144.00Hz";
          position = "1440x600";
          scale = 1;
        }
        # KOORUI
        {
          output = "DP-2";
          mode = "2560x1440@144.00Hz";
          position = "0x0";
          scale = 1;
          transform = 3;
        }
      ];
      hyprpaper = {
        randomWallpapers = {
          enable = true;
          query = "mountains";
          mapping = {
            "/home/${username}/.background-left" = [ "DP-2" ];
            "/home/${username}/.background-right" = [ "DP-1" ];
          };
        };
      };
      extraBindings = [
        # "CTRL ALT, TAB, hyprexpo:expo, toggle"
      ];
    };
    inputs.logitech.enable = true;
    nautilus.enable = true;
    networking = {
      enable = true;
      hostname = hostname;
    };
    obs_studio = {
      enable = true;
      gpu = "amd";
    };
    platformio.enable = true;
    printing.enable = true;
    sddm.enable = true;
    steam.enable = true;
    thunderbird.enable = true;
    tmux.enable = true;
    virtualization.qemu.enable = true;
    waybar.enable = true;
    waybar.theme = "rose";
    wofi.enable = true;
    zen.enable = true;
  };

  users.users.${username} = {
    isNormalUser = true;
    description = mainUser.name;
    extraGroups = [
      "wheel"
      "docker"
    ];
    shell = pkgs.zsh;
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  services.envfs.enable = true;

  system.stateVersion = "25.11";
}
