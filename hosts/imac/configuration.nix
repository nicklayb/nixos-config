{
  pkgs,
  stateVersion,
  username,
  mainUser,
  ...
}:

let
  partnerUsername = "evelynn";
  # PLACEHOLDER: assumed default per-user Electron install path; <USER> must be
  # replaced by the Windows account name once the real path is confirmed.
  cricutDesignSpaceExecutable = "C:\\Users\\<USER>\\AppData\\Local\\Programs\\Cricut Design Space\\Cricut Design Space.exe";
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
    # Static DHCP lease, see ./libvirt/default-network-host.xml
    rdpAddress = "192.168.122.50";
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

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.stateVersion = stateVersion;
}
