{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.codexDesktop;
  agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  options.myHome.apps.codexDesktop.enable = lib.mkEnableOption "the Codex Desktop client";

  config = lib.mkIf cfg.enable {
    home.packages = [ agents.chatgpt ];
  };
}
