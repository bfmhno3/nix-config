{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.dev.qwenCode;
in
{
  options.myHome.dev.qwenCode.enable = lib.mkEnableOption "the Qwen Code agent CLI";

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.unstable.qwen-code ];
  };
}
