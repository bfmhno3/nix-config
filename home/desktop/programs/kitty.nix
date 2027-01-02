{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.programs.kitty;
  themes = lib.filterAttrs (_: theme: theme ? kitty) (import ../themes);
in
{
  options.myHome.desktop.programs.kitty = {
    enable = lib.mkEnableOption "themed kitty configuration";
    theme = lib.mkOption {
      type = lib.types.enum (builtins.attrNames themes);
      description = "Theme that provides the kitty configuration";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.kitty = lib.mkMerge [
      {
        enable = true;
        settings = lib.mapAttrs (_: lib.mkDefault) {
          confirm_os_window_close = 0;
          shell = "fish";
          cursor_trail = 1;
        };
      }
      # Attribute names are collected even when disabled, while the theme is unset.
      (lib.optionalAttrs cfg.enable (
        lib.mapAttrsRecursive (_: lib.mkDefault) (themes.${cfg.theme}.kitty { inherit pkgs; })
      ))
    ];
    # Replaces the regular file left by the reconciled configuration.
    xdg.configFile."kitty/kitty.conf".force = true;
    home.packages = [ pkgs.fish ];
  };
}
