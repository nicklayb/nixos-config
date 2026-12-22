# Renders the Hyprland Lua configuration (Hyprland >= 0.57 only reads hyprland.lua).
{ config, lib, pkgs }:
let
  hyprlandConfig = config.mods.hyprland;
  toLua = lib.generators.toLua { };

  terminal = "alacritty";
  browser = "zen-twilight";
  fileManager = "dolphin";
  mainModifier = "SUPER";
  launcher =
    if hyprlandConfig.launcher == "anyrun" then
      "anyrun"
    else
      "pgrep -x wofi >/dev/null 2>&1 || wofi --show drun";

  workspaceNumbers = lib.range 1 10;
  splitRatios = [
    "0.2"
    "0.4"
    "0.6"
    "0.8"
    "1.0"
    "1.2"
    "1.4"
    "1.6"
    "1.8"
  ];
  resizeStepPixels = 100;
  # PipeWire volume control (wpctl ships with WirePlumber; pactl is not installed).
  wpctl = lib.getExe' pkgs.wireplumber "wpctl";
  defaultSink = "@DEFAULT_AUDIO_SINK@";
  defaultSource = "@DEFAULT_AUDIO_SOURCE@";
  volumeStepPercent = 10;
  # Upper bound for volume raises, as a ratio of 100% (prevents over-amplification).
  volumeMaximumRatio = "1.0";
  pictureInPictureTitles = [
    "Picture-in-Picture"
    "Incrustation vidéo"
  ];

  # Builds a binding attribute set matching the `mods.hyprland.extraBindings` shape.
  mkBinding = keys: action: options: { inherit keys action options; };

  # Hyprland keys bound to the workspace number (key 0 maps to workspace 10).
  workspaceKey = workspace: toString (lib.mod workspace 10);

  execute = command: "hl.dsp.exec_cmd(${toLua command})";

  workspaceBindings = lib.concatMap (workspace: [
    (mkBinding "${mainModifier} + ${workspaceKey workspace}" "hl.dsp.focus({ workspace = ${toString workspace} })" { })
    (mkBinding "${mainModifier} + SHIFT + ${workspaceKey workspace}" "hl.dsp.window.move({ workspace = ${toString workspace} })" { })
  ]) workspaceNumbers;

  splitRatioBindings = lib.imap1 (
    index: ratio:
    mkBinding "${mainModifier} + ALT + ${toString index}" "hl.dsp.layout(${toLua "splitratio ${ratio} exact"})" { }
  ) splitRatios;

  directionalBindings = lib.concatMap (
    direction:
    let
      resizeOffsetByDirection = {
        right = "x = ${toString resizeStepPixels}, y = 0";
        left = "x = -${toString resizeStepPixels}, y = 0";
        up = "x = 0, y = -${toString resizeStepPixels}";
        down = "x = 0, y = ${toString resizeStepPixels}";
      };
    in
    [
      (mkBinding "${mainModifier} + ${direction}" "hl.dsp.focus({ direction = ${toLua direction} })" { })
      (mkBinding "${mainModifier} + SHIFT + ${direction}" "hl.dsp.window.resize({ ${resizeOffsetByDirection.${direction}}, relative = true })" { })
      (mkBinding "${mainModifier} + ALT + ${direction}" "hl.dsp.window.swap({ direction = ${toLua direction} })" { })
    ]
  ) [ "left" "right" "up" "down" ];

  bindings = [
    (mkBinding "${mainModifier} + RETURN" (execute "uwsm app -- ${terminal}") { })
    (mkBinding "${mainModifier} + SHIFT + Q" "hl.dsp.window.close()" { })
    (mkBinding "${mainModifier} + E" (execute fileManager) { })
    (mkBinding "${mainModifier} + Z" (execute browser) { })
    (mkBinding "${mainModifier} + V" ''hl.dsp.window.float({ action = "toggle" })'' { })
    (mkBinding "${mainModifier} + D" (execute launcher) { })
    (mkBinding "${mainModifier} + P" (execute "~/.config/scripts/power-menu.sh") { })
    (mkBinding "${mainModifier} + W" (execute "~/.config/scripts/wikis.sh") { })
    (mkBinding "${mainModifier} + J" ''hl.dsp.layout("togglesplit")'' { })
    (mkBinding "${mainModifier} + L" (execute "loginctl lock-session") { })
    (mkBinding "${mainModifier} + SHIFT + F" ''hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })'' { })
    (mkBinding "${mainModifier} + X" (execute "hyprshot --clipboard-only -m output") { })
    (mkBinding "${mainModifier} + SHIFT + P" (execute "1password --quick-access") { })
    (mkBinding "${mainModifier} + SHIFT + X" (execute "hyprshot --clipboard-only -m region") { })
    (mkBinding "Print" (execute "hyprshot --clipboard-only -m region") { })
    (mkBinding "${mainModifier} + S" ''hl.dsp.workspace.toggle_special("magic")'' { })
    (mkBinding "${mainModifier} + SHIFT + S" ''hl.dsp.window.move({ workspace = "special:magic" })'' { })
    (mkBinding "${mainModifier} + mouse_down" ''hl.dsp.focus({ workspace = "e+1" })'' { })
    (mkBinding "${mainModifier} + mouse_up" ''hl.dsp.focus({ workspace = "e-1" })'' { })
    (mkBinding "XF86AudioRaiseVolume" (execute "${wpctl} set-volume -l ${volumeMaximumRatio} ${defaultSink} ${toString volumeStepPercent}%+") {
      locked = true;
      repeating = true;
    })
    (mkBinding "XF86AudioLowerVolume" (execute "${wpctl} set-volume ${defaultSink} ${toString volumeStepPercent}%-") {
      locked = true;
      repeating = true;
    })
    (mkBinding "XF86AudioMute" (execute "${wpctl} set-mute ${defaultSink} toggle") { locked = true; })
    (mkBinding "XF86AudioMicMute" (execute "${wpctl} set-mute ${defaultSource} toggle") { locked = true; })
    (mkBinding "${mainModifier} + mouse:272" "hl.dsp.window.drag()" { mouse = true; })
    (mkBinding "${mainModifier} + mouse:273" "hl.dsp.window.resize()" { mouse = true; })
  ]
  ++ directionalBindings
  ++ workspaceBindings
  ++ splitRatioBindings
  ++ hyprlandConfig.extraBindings;

  renderBinding =
    binding:
    let
      renderedOptions = lib.optionalString (binding.options != { }) ", ${toLua binding.options}";
    in
    "hl.bind(${toLua binding.keys}, ${binding.action}${renderedOptions})";

  # Drops unset optional monitor fields so Hyprland keeps its own defaults.
  renderMonitor =
    monitor: "hl.monitor(${toLua (lib.filterAttrs (_name: value: value != null) monitor)})";

  renderAnimation =
    leaf: speed: bezier: style:
    "hl.animation(${
      toLua (
        {
          inherit leaf speed bezier;
          enabled = true;
        }
        // lib.optionalAttrs (style != null) { inherit style; }
      )
    })";

  pictureInPictureRules = lib.imap0 (
    index: title:
    "hl.window_rule(${
      toLua {
        name = "picture-in-picture-${toString index}";
        match.title = title;
        float = true;
        no_dim = true;
        pin = true;
        force_rgbx = true;
      }
    })"
  ) pictureInPictureTitles;

  startupCommands = [
    "waybar"
    "lxqt-policykit-agent"
  ]
  ++ hyprlandConfig.extraExecOnce;

  generalConfig = {
    general = {
      gaps_in = hyprlandConfig.gaps;
      gaps_out = hyprlandConfig.gaps;
      border_size = 2;
      col = {
        active_border = {
          colors = [
            "rgba(ff65baee)"
            "rgba(ffab7dee)"
          ];
          angle = 45;
        };
        inactive_border = "rgba(595959aa)";
      };
      resize_on_border = false;
      allow_tearing = false;
      layout = "dwindle";
    };
    decoration = {
      rounding = 8;
      active_opacity = 0.98;
      inactive_opacity = 0.96;
      dim_inactive = hyprlandConfig.dimInactive;
      blur = {
        enabled = true;
        size = 3;
        passes = 1;
        vibrancy = 0.1696;
      };
    };
    cursor.inactive_timeout = hyprlandConfig.cursorInactiveTimeout;
    animations.enabled = true;
    dwindle.preserve_split = true;
    master.new_status = "master";
    misc = {
      force_default_wallpaper = -1;
      disable_hyprland_logo = false;
    };
    input = {
      kb_layout = "ca";
      kb_variant = "multix";
      kb_model = "";
      kb_options = "";
      kb_rules = "";
      follow_mouse = 1;
      sensitivity = 0;
      touchpad = {
        natural_scroll = false;
        disable_while_typing = false;
      };
    };
  };
in
lib.concatLines (
  map renderMonitor hyprlandConfig.monitor
  ++ [
    ''hl.env("XCURSOR_SIZE", "24")''
    ''hl.env("HYPRCURSOR_SIZE", "24")''
    "hl.config(${toLua generalConfig})"
    # Ease curves: https://easings.net/
    ''hl.curve("easeInOut", { type = "bezier", points = { { 0.83, 0 }, { 0.17, 1 } } })''
    (renderAnimation "windows" 6 "easeInOut" "slide")
    (renderAnimation "windowsOut" 6 "default" "slide")
    (renderAnimation "border" 10 "default" null)
    (renderAnimation "borderangle" 8 "default" null)
    (renderAnimation "fade" 6 "default" null)
    (renderAnimation "workspaces" 6 "easeInOut" null)
    ''hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })''
  ]
  ++ map (gesture: "hl.gesture(${toLua gesture})") hyprlandConfig.gestures
  ++ map renderBinding bindings
  ++ [
    ''hl.window_rule({ name = "suppress-maximize-events", match = { class = ".*" }, suppress_event = "maximize" })''
    ''hl.window_rule({ name = "youtube-no-dim", match = { title = "(.*)YouTube(.*)" }, no_dim = true })''
    ''hl.window_rule({ name = "plex-no-dim", match = { title = "Plex(.*)" }, no_dim = true })''
  ]
  ++ pictureInPictureRules
  ++ [
    ''
      hl.on("hyprland.start", function()
      ${lib.concatMapStrings (command: "  hl.exec_cmd(${toLua command})\n") startupCommands}end)''
  ]
)
