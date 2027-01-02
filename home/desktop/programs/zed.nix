{ config, lib, ... }:
let
  cfg = config.myHome.desktop.programs.zed;
  themes = lib.filterAttrs (_: theme: theme ? zed) (import ../themes);
  theme = themes.${cfg.theme}.zed;
in
{
  options.myHome.desktop.programs.zed = {
    enable = lib.mkEnableOption "themed Zed configuration";
    theme = lib.mkOption {
      type = lib.types.enum (builtins.attrNames themes);
      description = "Theme that provides the Zed configuration";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.zed-editor = {
      enable = true;
      package = lib.mkIf config.myHome.apps.productivity.enable null;
      userSettings = lib.mapAttrsRecursive (_: lib.mkDefault) theme.userSettings;
      userKeymaps = theme.userKeymaps;
    };
  };
}
