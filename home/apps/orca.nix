{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.orca;
in
{
  options.myHome.apps.orca.enable = lib.mkEnableOption "the Orca desktop app";

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.llm-agents.orca ];
  };
}
