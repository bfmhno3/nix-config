{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.utilities;
in
{
  options.myHome.apps.utilities.enable = lib.mkEnableOption "desktop utilities";
  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      keepassxc
      qalculate-gtk
      pavucontrol
      gnome-disk-utility
      baobab
    ];
  };
}
