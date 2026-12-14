{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.zcode;
  agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  options.myHome.apps.zcode.enable = lib.mkEnableOption "the ZCode desktop app";

  config = lib.mkIf cfg.enable {
    home.packages = [ agents.zcode ];
  };
}
