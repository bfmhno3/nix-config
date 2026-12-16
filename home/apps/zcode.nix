{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.zcode;
in
{
  options.myHome.apps.zcode.enable = lib.mkEnableOption "the ZCode desktop app";

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.llm-agents.zcode ];
  };
}
