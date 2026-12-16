{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.codexDesktop;
in
{
  options.myHome.apps.codexDesktop.enable = lib.mkEnableOption "the Codex Desktop client";

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.llm-agents.chatgpt ];
  };
}
