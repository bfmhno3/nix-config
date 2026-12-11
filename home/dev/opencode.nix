{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.dev.opencode;
in
{
  options.myHome.dev.opencode.enable = lib.mkEnableOption "the OpenCode agent CLI";

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.unstable.opencode ];
  };
}
