{
  pkgs,
  mainUser,
  username,
  hostname,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  home-manager.users.${username} = {
    astronvim.features.copilot = false;
  };

  mods = {
    _1password.enable = true;
    anyrun.enable = true;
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
    claude.enable = true;
    distributedBuilders.enable = true;
    docker.enable = true;
    deluge.enable = true;
    draftline.enable = true;
    flatpak.enable = true;
    gimp.enable = true;
    hyprland = {
      enable = true;
      launcher = "anyrun";
      monitor = [
        # KOORUI Horizontal (vertical: position = "0x0"; transform = 3;)
        {
          output = "DP-3";
          mode = "2560x1440@144.00Hz";
          position = "0x0";
          scale = 1;
        }
        # ASUS
        {
          output = "DP-2";
          mode = "2560x1440@144.00Hz";
          position = "2560x0";
          scale = 1;
        }
      ];
      hyprpaper = {
        randomWallpapers = {
          enable = true;
          query = "mountains";
          mapping = {
            "/home/${username}/.background-left" = [ "DP-3" ];
            "/home/${username}/.background-right" = [ "DP-2" ];
          };
        };
      };
      extraBindings = [
        # "CTRL ALT, TAB, hyprexpo:expo, toggle"
      ];
    };
    inputs.logitech.enable = true;
    inputs.immurok.enable = true;
    inputs.umc202hd.enable = true;
    nautilus.enable = true;
    networking = {
      enable = true;
      hostname = hostname;
    };
    node-exporter.enable = true;
    obs_studio = {
      enable = true;
      gpu = "amd";
    };
    opn-api.enable = true;
    platformio.enable = true;
    printing.enable = true;
    remmina.enable = true;
    sddm.enable = true;
    steam.enable = true;
    thunderbird.enable = true;
    tmux.enable = true;
    uv.enable = true;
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

  environment.systemPackages = [
    pkgs.godot_4
    pkgs.freecad
    pkgs.kicad
  ];

  networking.firewall = {
    # Ports for Robotnic
    allowedTCPPorts = [
      4040
      4041
    ];
  };

  system.stateVersion = "25.11";
}
