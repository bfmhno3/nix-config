{ config, lib, ... }:
let
  cfg = config.mySystem.desktop.sunshine;
in
{
  options.mySystem.desktop.sunshine.enable = lib.mkEnableOption "Sunshine game stream host";

  # The firewall stays closed: only trusted interfaces such as the EasyTier mesh
  # can reach the host.
  config = lib.mkIf cfg.enable {
    services.sunshine.enable = true;
  };
}
