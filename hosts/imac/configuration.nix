{
  pkgs,
  stateVersion,
  username,
  mainUser,
  ...
}:

let
  partnerUsername = "evelynn";
  # Backslashes must be doubled: in a Nix string "\U" silently becomes "U".
  cricutDesignSpaceExecutable = "C:\\Users\\Nicolas Boisvert\\AppData\\Local\\Programs\\Cricut Design Space\\Cricut Design Space.exe";
in
{
  imports = [
    ./hardware-configuration.nix
  ];

  mods._1password.enable = true;
  mods.alacritty.enable = true;
  mods.bluetooth = {
    enable = true;
    blueman = false;
  };
  mods.plasma.enable = true;
  mods.plasma.withSddm = true;
  mods.printing.enable = true;
  mods.zen.enable = true;
  mods.virtualization.winapps = {
    enable = true;
    vmName = "win10";
    rdpAddress = "192.168.122.50";
    # Slightly below the native 2560x1440 panel so maximized windows don't
    # slide under the Plasma panel (tuned by hand).
    remoteResolution = "2500x1350";
    users = [
      username
      partnerUsername
    ];
    applications.cricut-design-space = {
      displayName = "Cricut Design Space";
      windowsExecutable = cricutDesignSpaceExecutable;
    };
  };

  environment.systemPackages = [
    pkgs.mbpfan
    pkgs.handbrake
    pkgs.abcde
    pkgs.vim
  ];

  systemd.services.mbpfan = {
    wantedBy = [ "multi-user.target" ];
    enable = true;
    serviceConfig = {
      User = "root";
      Group = "root";
      ExecStart = "${pkgs.mbpfan}/bin/mbpfan -f";
    };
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

  users.users.${partnerUsername} = {
    isNormalUser = true;
    description = "Eve-Lynn Laforme";
  };

  users.groups.family = {
    gid = 1500;
    members = [
      username
      partnerUsername
    ];
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.stateVersion = stateVersion;
}
