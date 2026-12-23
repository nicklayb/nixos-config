# WinApps: runs applications from a libvirt Windows VM as seamless Linux
# windows (FreeRDP RemoteApp). Installs winapps, its launcher and FreeRDP 3,
# enables QEMU/KVM and writes ~/.config/winapps/winapps.conf.
# Credentials are kept out of the Nix store, in a user-managed file
# (see `credentialsFileName`), read at runtime.
# WinApps only reads a per-user config (~/.config/winapps/winapps.conf), so it
# is written through home-manager for every user listed in `users`.
# Each entry of `applications` becomes a system-wide desktop entry launching
# the Windows executable with `winapps manual`.
{
  config,
  lib,
  pkgs,
  inputs,
  system,
  username,
  stateVersion,
  ...
}:
let
  settings = config.mods.virtualization.winapps;
  winappsPackages = inputs.winapps.packages.${system};

  backend = "libvirt";
  # WinApps calls bare `virsh`, which defaults to the per-user session for
  # non-root users; the VM lives in the system instance.
  libvirtSystemUri = "qemu:///system";
  # WinApps refuses to start unless the user is in both groups.
  libvirtGroup = "libvirtd";
  kvmGroup = "kvm";
  rdpPort = 3389;
  baseRdpFlags = "/cert:tofu /sound /microphone +home-drive";
  rdpFlags =
    if settings.remoteResolution == null then
      baseRdpFlags
    else
      "${baseRdpFlags} /size:${settings.remoteResolution}";
  displayScale = 100;
  configDirectory = ".config/winapps";
  credentialsFileName = "credentials.conf";
  credentialsPath = "$HOME/${configDirectory}/${credentialsFileName}";
  desktopEntryPrefix = "winapps";
  desktopCategories = [ "Graphics" ];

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

  # Home-manager configuration writing winapps.conf for one user. The
  # stateVersion default only matters for users not otherwise managed by
  # home-manager.
  userConfiguration = _user: {
    home.stateVersion = lib.mkDefault stateVersion;
    home.file."${configDirectory}/winapps.conf".text = configuration;
  };

  # Wrapper script running the Windows executable through `winapps manual`.
  # Keeping the Windows path in a shell script avoids the .desktop Exec
  # escaping rules for backslashes and spaces.
  makeLauncher =
    name: application:
    pkgs.writeShellScript "${desktopEntryPrefix}-${name}" ''
      exec ${winappsPackages.winapps}/bin/winapps manual ${lib.escapeShellArg application.windowsExecutable}
    '';

  makeDesktopItem =
    name: application:
    pkgs.makeDesktopItem {
      name = "${desktopEntryPrefix}-${name}";
      desktopName = application.displayName;
      exec = "${makeLauncher name application}";
      icon = application.icon;
      categories = desktopCategories;
    };

  applicationModule = lib.types.submodule {
    options = {
      displayName = lib.mkOption {
        type = lib.types.str;
        description = "Name shown in the application menu.";
      };
      windowsExecutable = lib.mkOption {
        type = lib.types.str;
        description = "Full Windows path of the executable, e.g. C:\\Program Files\\App\\App.exe.";
      };
      icon = lib.mkOption {
        type = lib.types.nullOr (lib.types.either lib.types.path lib.types.str);
        default = null;
        description = "Icon file path or icon theme name.";
      };
    };
  };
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
      remoteResolution = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "2560x1440";
        description = ''
          Size of the remote Windows session (FreeRDP `/size:`). Should match
          the local screen, otherwise maximized RemoteApp windows stay confined
          to FreeRDP's small default area.
        '';
      };
      users = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ username ];
        description = "Users receiving a winapps.conf through home-manager.";
      };
      applications = lib.mkOption {
        type = lib.types.attrsOf applicationModule;
        default = { };
        description = "Windows applications exposed as desktop entries, keyed by identifier.";
      };
    };
  };
  config = lib.mkIf settings.enable {
    mods.virtualization.qemu.enable = true;

    environment.sessionVariables.LIBVIRT_DEFAULT_URI = libvirtSystemUri;

    environment.systemPackages = [
      winappsPackages.winapps
      winappsPackages.winapps-launcher
      pkgs.freerdp
    ]
    ++ lib.mapAttrsToList makeDesktopItem settings.applications;

    home-manager.users = lib.genAttrs settings.users userConfiguration;

    # Every WinApps user must reach the system libvirt instance without sudo.
    users.users = lib.genAttrs settings.users (_username: {
      extraGroups = [
        libvirtGroup
        kvmGroup
      ];
    });
  };
}
