{ config, lib, ... }:
let
  cfg = config.myHome.desktop.programs.fastfetch;
  themes = lib.filterAttrs (_: theme: theme ? fastfetch) (import ../themes);
in
{
  options.myHome.desktop.programs.fastfetch = {
    enable = lib.mkEnableOption "themed fastfetch configuration";
    theme = lib.mkOption {
      type = lib.types.enum (builtins.attrNames themes);
      description = "Theme that provides the fastfetch configuration";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.fastfetch = {
      enable = true;
      package = lib.mkIf config.myHome.core.packages.enable null;
      settings = themes.${cfg.theme}.fastfetch;
    };
  };
}
