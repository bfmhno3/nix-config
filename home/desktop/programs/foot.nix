{ config, lib, ... }:
let
  cfg = config.myHome.desktop.programs.foot;
  themes = lib.filterAttrs (_: theme: theme ? foot) (import ../themes);
in
{
  options.myHome.desktop.programs.foot = {
    enable = lib.mkEnableOption "themed foot configuration";
    theme = lib.mkOption {
      type = lib.types.enum (builtins.attrNames themes);
      description = "Theme that provides the foot configuration";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.foot = {
      enable = true;
      settings = themes.${cfg.theme}.foot;
    };
    xdg.configFile."foot/foot.ini".force = true;
  };
}
