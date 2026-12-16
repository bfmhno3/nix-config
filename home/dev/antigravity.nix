{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.dev.antigravity;
in
{
  options.myHome.dev.antigravity.enable =
    lib.mkEnableOption "the Google Antigravity IDE, CLI, Hub, and ACP server";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.unstable.antigravity-ide
      pkgs.llm-agents.antigravity-cli
      pkgs.llm-agents.antigravity-hub
      pkgs.unstable.antigravity-acp
    ];
  };
}
