{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.dev.deepseekHarness;
in
{
  options.myHome.dev.deepseekHarness.enable = lib.mkEnableOption "the DeepSeek Harness agent CLI";

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.unstable.deepseek-harness ];
  };
}
