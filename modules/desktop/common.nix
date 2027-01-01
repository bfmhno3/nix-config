{ config, lib, ... }:
let
  cfg = config.mySystem.desktop.common;
in
{
  options.mySystem.desktop.common.enable = lib.mkEnableOption "common desktop services";

  config = lib.mkIf cfg.enable {
    services = {
      printing.enable = true;
      pulseaudio.enable = false;
      pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
      };
      geoclue2.enable = true;
      # Nothing reads text aloud here; this also drops the MBROLA voice data.
      speechd.enable = false;
    };
    security.polkit.enable = true;

  };
}
