{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  cfg = config.myHome.dev;
  cliPackages = {
    codex = "codex";
    claudeCode = "claude-code";
    opencode = "opencode";
    qwenCode = "qwen-code";
    deepseekHarness = "dsh";
    kimiCode = "kimi-code";
    codebuddy = "codebuddy-code";
    mimoCode = "mimo-code";
    minimaxCode = "minimax-code";
    qoderCliCn = "qoder-cli-cn";
    ccusage = "ccusage";
    pdfvision = "pdfvision";
  };
in
{
  options.myHome.dev = lib.mapAttrs (_: package: {
    enable = lib.mkEnableOption "the ${package} CLI";
  }) cliPackages;

  config.home.packages = map (package: agents.${package}) (
    builtins.attrValues (lib.filterAttrs (key: _: cfg.${key}.enable) cliPackages)
  );
}
