# WinApps: runs applications from a libvirt Windows VM as seamless Linux
# windows (FreeRDP RemoteApp). Installs winapps, its launcher and FreeRDP 3,
# enables QEMU/KVM and writes ~/.config/winapps/winapps.conf.
# Credentials are kept out of the Nix store, in a user-managed file
# (see `credentialsFileName`), read at runtime.
{
  config,
  lib,
  pkgs,
  inputs,
  system,
  username,
  ...
}:
let
  settings = config.mods.virtualization.winapps;
  winappsPackages = inputs.winapps.packages.${system};

  backend = "libvirt";
  rdpPort = 3389;
  rdpFlags = "/cert:tofu /sound /microphone +home-drive";
  displayScale = 100;
  configDirectory = ".config/winapps";
  credentialsFileName = "credentials.conf";
  credentialsPath = "$HOME/${configDirectory}/${credentialsFileName}";

  # Prints RDP_PASS from the credentials file; used through FREERDP_ASKPASS so
  # the password never appears on the FreeRDP command line.
  askPassword = pkgs.writeShellScript "winapps-ask-password" ''
    source "${credentialsPath}"
    printf '%s' "$RDP_PASS"
  '';

  configuration = ''
    WAFLAVOR="${backend}"
    VM_NAME="${settings.vmName}"
    RDP_IP="${settings.rdpAddress}"
    RDP_PORT="${toString rdpPort}"
    RDP_DOMAIN=""
    RDP_ASKPASS="${askPassword}"
    RDP_SCALE="${toString displayScale}"
    RDP_FLAGS="${rdpFlags}"
    REMOVABLE_MEDIA="/run/media"
    DEBUG="true"
    AUTOPAUSE="off"

    # RDP_USER (and RDP_PASS, read by RDP_ASKPASS) live outside the Nix store.
    if [ -f "${credentialsPath}" ]; then
      source "${credentialsPath}"
    fi
  '';
in
{
  options = {
    mods.virtualization.winapps = {
      enable = lib.mkEnableOption "Enables WinApps (Windows apps over FreeRDP RemoteApp)";
      vmName = lib.mkOption {
        type = lib.types.str;
        default = "RDPWindows";
        description = "Name of the libvirt domain running Windows.";
      };
      rdpAddress = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "IPv4 address of the Windows VM; empty lets WinApps detect it.";
      };
    };
  };
  config = lib.mkIf settings.enable {
    mods.virtualization.qemu.enable = true;

    environment.systemPackages = [
      winappsPackages.winapps
      winappsPackages.winapps-launcher
      pkgs.freerdp
    ];

    home-manager.users.${username} = {
      home.file."${configDirectory}/winapps.conf".text = configuration;
    };
  };
}
