{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.dev.lazygit;
in
{
  options.myHome.dev.lazygit.enable = lib.mkEnableOption "lazygit";
  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.lazygit ];
    home.shellAliases.lg = "lazygit";
  };
}
