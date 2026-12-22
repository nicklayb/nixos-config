# PipeWire audio stack with the Behringer UMC202HD set as preferred profile, default output and graph driver.
{ config, lib, ... }:
let
  umcDeviceName = "alsa_card.usb-BEHRINGER_UMC202HD_192k-00";
  umcOutputNodePattern = "~alsa_output.usb-BEHRINGER_UMC202HD_192k-00.*";
  umcPreferredProfile = "HiFi";
  # Higher than any other sink so the UMC202HD becomes the default output and graph driver
  umcPriority = 2000;
  # WirePlumber 0.5.19 deadlocks while creating the UCM SplitPCM loopback nodes of this card,
  # which hangs every PulseAudio client (e.g. Zen freezes playing its context menu sound).
  umcSplitPcmEnabled = false;
in
{
  options = {
    mods.inputs.umc202hd = {
      enable = lib.mkEnableOption "Enables Behringer UMC202HD audio interface";
    };
  };
  config = lib.mkIf config.mods.inputs.umc202hd.enable {
    security.rtkit.enable = true;
    services.pulseaudio.enable = false;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
      jack.enable = true;
      wireplumber.extraConfig."51-umc202hd" = {
        "monitor.alsa.rules" = [
          {
            matches = [ { "device.name" = umcDeviceName; } ];
            actions.update-props = {
              "device.profile" = umcPreferredProfile;
              "api.alsa.split-enable" = umcSplitPcmEnabled;
            };
          }
          {
            matches = [ { "node.name" = umcOutputNodePattern; } ];
            actions.update-props = {
              "priority.session" = umcPriority;
              "priority.driver" = umcPriority;
            };
          }
        ];
      };
    };
  };
}
