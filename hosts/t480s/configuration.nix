{
  lib,
  pkgs,
  stateVersion,
  username,
  hostname,
  mainUser,
  system,
  inputs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  environment.systemPackages = [
    pkgs.obs-studio
    pkgs.brightnessctl
    (pkgs.nnn.override { withNerdIcons = true; })
    inputs.plexm3u.packages.${system}.default
  ];

  home-manager.users.${username} = {
    xdg.configFile = {
      "hypr/scripts/lidclosed".source = ./scripts/lidclosed.sh;
    };
  };

  systemd.user.services.lid_switch = {
    enable = true;
    unitConfig = {
      type = "oneshot";
    };
    description = "Lid switch handler";
    after = [ "graphical-session.target" ];
    serviceConfig = {
      execStart =
        let
          script = pkgs.writeShellApplication {
            name = "lidclosed";
            text = ./scripts/lidclosed.sh;
          };
        in
        lib.getExe script;
    };
  };

  mods = {
    _1password.enable = true;
    alacritty = {
      enable = true;
      fontSize = 10;
    };
    anyrun.enable = true;
    bluetooth.enable = true;
    claude.enable = true;
    dbeaver.enable = true;
    deluge.enable = true;
    distributedBuilders.enable = true;
    docker.enable = true;
    firefox.enable = true;
    github.enable = true;
    hyprland = {
      enable = true;
      launcher = "anyrun";
      hyprlock = {
        battery = true;
      };
      monitor = [
        {
          output = "eDP-1";
          mode = "1920x1080@60.00Hz";
          position = "0x1440";
          scale = 1;
        }
        {
          output = "HDMI-A-2";
          mode = "2560x1440@120.00Hz";
          position = "0x0";
          scale = 1;
        }
        {
          output = "DP-1";
          mode = "3440x1440@120.00Hz";
          position = "0x0";
          scale = 1;
        }
        {
          output = "DP-3";
          mode = "3440x1440@120.00Hz";
          position = "0x0";
          scale = 1;
        }
        {
          output = "DP-4";
          mode = "3440x1440@120.00Hz";
          position = "0x0";
          scale = 1;
        }
      ];
      hyprpaper = {
        randomWallpapers = {
          enable = true;
          query = "mountains";
          mapping = {
            "/home/${username}/.background" = [ "eDP-1" ];
            "/home/${username}/.background-external" = [
              "HDMI-A-2"
              "DP-1"
              "DP-3"
              "DP-4"
            ];
          };
        };
      };
      extraBindings = [
        {
          keys = "switch:on:Lid Switch";
          action = ''hl.dsp.exec_cmd("~/.config/hypr/scripts/lidclosed")'';
          options.locked = true;
        }
        {
          keys = "switch:off:Lid Switch";
          action = ''hl.dsp.exec_cmd("hyprctl reload")'';
          options.locked = true;
        }
        {
          keys = "SUPER + SHIFT + M";
          action = ''hl.dsp.exec_cmd("~/.config/scripts/monitors.sh")'';
        }
        {
          keys = "XF86Display";
          action = ''hl.dsp.exec_cmd("~/.config/scripts/monitors.sh")'';
        }
        {
          keys = "XF86Favorites";
          action = ''hl.dsp.exec_cmd("anyrun")'';
        }
        {
          keys = "XF86MonBrightnessUp";
          action = ''hl.dsp.exec_cmd("brightnessctl set +10%")'';
        }
        {
          keys = "XF86MonBrightnessDown";
          action = ''hl.dsp.exec_cmd("brightnessctl set 10%-")'';
        }
      ];
      gestures = [
        {
          fingers = 4;
          direction = "horizontal";
          action = "workspace";
        }
      ];
    };
    inputs.logitech.enable = true;
    inputs.touchpad.enable = true;
    insomnia.enable = true;
    nautilus.enable = true;
    networking = {
      enable = true;
      hostname = hostname;
    };
    opn-api = {
      enable = true;
    };
    platformio.enable = true;
    playstation.enable = true;
    printing.enable = true;
    steam.enable = true;
    tmux.enable = true;
    thunderbird.enable = true;
    sddm.enable = true;
    waybar.enable = true;
    waybar.theme = "rose";
    wofi.enable = true;
    zed.enable = true;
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

  system.stateVersion = stateVersion;
}
