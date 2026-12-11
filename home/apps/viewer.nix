{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.viewer;
in
{
  options.myHome.apps.viewer.enable = lib.mkEnableOption "document and image viewers";
  config = lib.mkIf cfg.enable {
    programs.zathura.enable = true;
    home.packages = [ pkgs.loupe ];
  };
}
