{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.orca;
  agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  options.myHome.apps.orca.enable = lib.mkEnableOption "the Orca desktop app";

  config = lib.mkIf cfg.enable {
    home.packages = [ agents.orca ];
  };
}
