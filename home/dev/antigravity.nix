{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.dev.antigravity;
  agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  options.myHome.dev.antigravity.enable =
    lib.mkEnableOption "the Google Antigravity IDE, CLI, Hub, and ACP server";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.unstable.antigravity-ide
      agents.antigravity-cli
      agents.antigravity-hub
      pkgs.unstable.antigravity-acp
    ];
  };
}
