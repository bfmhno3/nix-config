{ config, lib, ... }:
let
  cfg = config.myHome.desktop.common.theme;
in
{
  options.myHome.desktop.common.theme.enable = lib.mkEnableOption "desktop theme integration";
  config = lib.mkIf cfg.enable {
    gtk.enable = false;
    home.sessionVariables = {
      QT_QPA_PLATFORMTHEME = lib.mkForce "kde";
    }
    // lib.optionalAttrs config.myHome.desktop.common.inputMethod.enable {
      QT_IM_MODULE = "fcitx";
    };
    qt = {
      enable = true;
      platformTheme.name = "kde";
    };
  };
}
