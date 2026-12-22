{
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  monitorType = lib.types.submodule {
    options = {
      output = lib.mkOption {
        description = "Monitor output name (e.g. DP-1)";
        type = lib.types.str;
      };
      mode = lib.mkOption {
        description = "Resolution and refresh rate (e.g. 2560x1440@144.00Hz)";
        type = lib.types.str;
        default = "preferred";
      };
      position = lib.mkOption {
        description = "Monitor position (e.g. 0x0)";
        type = lib.types.str;
        default = "auto";
      };
      scale = lib.mkOption {
        description = "Monitor scale";
        type = lib.types.either lib.types.str lib.types.number;
        default = "auto";
      };
      transform = lib.mkOption {
        description = "Monitor transform (0-7), null keeps Hyprland's default";
        type = lib.types.nullOr (lib.types.ints.between 0 7);
        default = null;
      };
      disabled = lib.mkOption {
        description = "Disables the monitor, null keeps Hyprland's default";
        type = lib.types.nullOr lib.types.bool;
        default = null;
      };
    };
  };

  bindingType = lib.types.submodule {
    options = {
      keys = lib.mkOption {
        description = "Key combination (e.g. \"SUPER + SHIFT + M\")";
        type = lib.types.str;
      };
      action = lib.mkOption {
        description = "Raw Lua dispatcher expression (e.g. hl.dsp.exec_cmd(\"foot\"))";
        type = lib.types.str;
      };
      options = lib.mkOption {
        description = "hl.bind options (locked, repeating, mouse, ...)";
        type = lib.types.attrsOf lib.types.bool;
        default = { };
      };
    };
  };
in
{
  options = {
    mods.hyprland = {
      enable = lib.mkEnableOption "Enables Hyprland";
      monitor = lib.mkOption {
        description = "Hyprland monitors, rendered as `hl.monitor(...)` calls";
        type = lib.types.listOf monitorType;
        default = [ ];
      };
      hyprlock = {
        battery = lib.mkEnableOption "Enables Battery display in hyprlock";
      };
      hyprpaper = {
        randomWallpapers = {
          enable = lib.mkEnableOption "Enables random wallpapers";
          query = lib.mkOption {
            description = "Query to use with Unsplash";
            type = lib.types.str;
          };
          mapping = lib.mkOption {
            description = "Monitor / wallpaper mapping";
            type = lib.types.attrsOf (lib.types.listOf lib.types.str);
          };
          timerConfig = lib.mkOption {
            description = "Timer to update the wallpapers";
            type = lib.types.attrs;
            default = {
              OnBootSec = "5min";
              OnUnitActiveSec = "2h";
              Persistent = true;
            };
          };
        };
      };
      launcher = lib.mkOption {
        description = "Sets launcher";
        type = lib.types.enum [
          "wofi"
          "anyrun"
        ];
        default = "wofi";
      };
      wallpapers = lib.mkOption {
        description = "Hyprpaper wallpapers";
        type = lib.types.listOf lib.types.str;
        default = [ ];
      };
      wallpaperPreloads = lib.mkOption {
        description = "Hyprpaper preloads";
        type = lib.types.listOf lib.types.str;
        default = [ "/home/${username}/.background" ];
      };
      extraBindings = lib.mkOption {
        description = "Extra bindings to register, rendered as `hl.bind(...)` calls";
        type = lib.types.listOf bindingType;
        default = [ ];
      };
      extraExecOnce = lib.mkOption {
        description = "Extra exec one";
        type = lib.types.listOf lib.types.str;
        default = [ ];
      };
      gestures = lib.mkOption {
        description = "Trackpad gestures, rendered as `hl.gesture(...)` calls";
        type = lib.types.listOf (
          lib.types.attrsOf (
            lib.types.oneOf [
              lib.types.str
              lib.types.int
              lib.types.bool
            ]
          )
        );
        default = [ ];
        example = [
          {
            fingers = 4;
            direction = "horizontal";
            action = "workspace";
          }
        ];
      };
      cursorInactiveTimeout = lib.mkOption {
        description = "Timeout before the cursor disappears from inactivity";
        type = lib.types.int;
        default = 15;
      };
      gtkTheme = {
        package = lib.mkOption {
          description = "GTK theme package";
          type = lib.types.package;
          default = pkgs.tokyonight-gtk-theme;
        };
        name = lib.mkOption {
          description = "GTK theme name";
          type = lib.types.str;
          default = "Tokyonight-Dark";
        };
      };
      hypridle = {
        timers = {
          sleep = lib.mkOption {
            description = "Sleep timer";
            type = lib.types.str;
            default = "1800";
          };
          lock = lib.mkOption {
            description = "Lock timer";
            type = lib.types.str;
            default = "300";
          };
        };
      };
      gaps = lib.mkOption {
        description = "Gaps between windows, both in and out";
        type = lib.types.int;
        default = 5;
      };
      dimInactive = lib.mkOption {
        description = "Dim inactive windows";
        type = lib.types.bool;
        default = true;
      };
    };
  };
  config = lib.mkIf config.mods.hyprland.enable {
    services.xserver.enable = true;
    programs.hyprland = {
      enable = true;
      withUWSM = true;
    };

    environment.pathsToLink = [
      "/share/xdg-desktop-portal"
      "/share/applications"
    ];

    environment.systemPackages = [
      pkgs.hyprpaper
      pkgs.hyprlock
      pkgs.hypridle
      pkgs.hyprshot
      pkgs.hyprpolkitagent
      pkgs.acpi
      pkgs.libnotify
      pkgs.kdePackages.qtmultimedia
      pkgs.wl-clipboard
      pkgs.qt5.qtgraphicaleffects
      pkgs.lxqt.lxqt-policykit
    ];

    security.polkit.enable = true;

    home-manager.users.${username} = {
      xdg.configFile = {
        "gtk-4.0/assets".source =
          "${config.mods.hyprland.gtkTheme.package}/share/themes/${config.mods.hyprland.gtkTheme.name}/gtk-4.0/assets";
        "gtk-4.0/gtk.css".source =
          "${config.mods.hyprland.gtkTheme.package}/share/themes/${config.mods.hyprland.gtkTheme.name}/gtk-4.0/gtk.css";
        "gtk-4.0/gtk-dark.css".source =
          "${config.mods.hyprland.gtkTheme.package}/share/themes/${config.mods.hyprland.gtkTheme.name}/gtk-4.0/gtk-dark.css";
      };

      gtk = {
        enable = true;

        iconTheme = {
          package = pkgs.adwaita-icon-theme;
          name = "Adwaita";
        };
      };

      xdg.portal = {
        enable = true;
        xdgOpenUsePortal = true;
        extraPortals = [
          pkgs.xdg-desktop-portal-hyprland
          pkgs.xdg-desktop-portal-gtk
        ];
      };

      home.pointerCursor = {
        gtk.enable = true;
        x11.enable = true;
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 16;
      };

      services.dunst.enable = true;

      # The catppuccin port only ships a hyprlang `source` file, which the Lua config cannot load.
      catppuccin.hyprland.enable = false;

      wayland.windowManager.hyprland = {
        enable = true;
        # Hyprland >= 0.57 only reads hyprland.lua; hyprland.conf is ignored.
        configType = "lua";
        extraConfig = import ./hyprland.nix { inherit config lib; };
        plugins = [
          pkgs.hyprlandPlugins.hyprspace
        ];
      };
      services.hyprpaper =
        let
          randomWallpapers = config.mods.hyprland.hyprpaper.randomWallpapers;
          preloads =
            if randomWallpapers.enable then
              lib.mapAttrsToList (name: value: name) randomWallpapers.mapping
            else
              config.mods.hyprland.wallpaperPreloads;

          wallpapers =
            if randomWallpapers.enable then

              lib.concatLists (
                lib.mapAttrsToList (
                  wallpaper: monitors:
                  map (monitor: {
                    monitor = monitor;
                    path = wallpaper;
                  }) monitors
                ) randomWallpapers.mapping
              )
            else
              config.mods.hyprland.wallpapers;
        in
        {
          enable = true;
          settings = import ./hyprpaper.nix {
            preloads = preloads;
            wallpapers = wallpapers;
          };
        };
      services.hypridle = {
        enable = true;
        settings = import ./hypridle.nix {
          inherit pkgs;
          timers = config.mods.hyprland.hypridle.timers;
        };
      };
      programs.hyprlock = {
        enable = true;
        settings = import ./hyprlock.nix { battery = config.mods.hyprland.hyprlock.battery; };
      };
    };
    systemd.user.services.switch-wallpapers =
      lib.mkIf config.mods.hyprland.hyprpaper.randomWallpapers.enable
        {
          description = "Update wallpaper";
          serviceConfig =
            let
              localScript = pkgs.writeShellScript "change-wallpaper" (builtins.readFile ./pull-wallpaper.sh);
              scriptBody = builtins.concatStringsSep "\n" (
                lib.concatLists (
                  lib.mapAttrsToList (wallpaper: monitors: [
                    "${localScript} \"${config.mods.hyprland.hyprpaper.randomWallpapers.query}\" \"${wallpaper}\""
                  ]) config.mods.hyprland.hyprpaper.randomWallpapers.mapping
                )
              );
              script = pkgs.writeShellApplication {
                name = "change-wallpapers";
                runtimeInputs = [
                  pkgs.curl
                  pkgs.jq
                ];
                text = ''
                  #!/usr/bin/env sh
                  ${scriptBody}

                  systemctl restart hyprpaper --user
                '';
              };
            in
            {
              Type = "oneshot";
              ExecStart = "${script}/bin/change-wallpapers";
            };
        };

    systemd.user.timers.switch-wallpapers =
      lib.mkIf config.mods.hyprland.hyprpaper.randomWallpapers.enable
        {
          description = "Update wallpapers automatically";

          timerConfig = config.mods.hyprland.hyprpaper.randomWallpapers.timerConfig;

          wantedBy = [ "timers.target" ];
        };
  };
}
