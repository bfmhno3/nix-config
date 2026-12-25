{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.misterDownloadManager;
in
{
  options.myHome.apps.misterDownloadManager.enable = lib.mkEnableOption "Mister Download Manager";

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.misterdownloadmanager ];
  };
}
