{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.programs.fish;
  themes = lib.filterAttrs (_: theme: theme ? fish) (import ../themes);
  theme = themes.${cfg.theme}.fish { inherit config lib pkgs; };
in
{
  options.myHome.desktop.programs.fish = {
    enable = lib.mkEnableOption "themed fish configuration";
    theme = lib.mkOption {
      type = lib.types.enum (builtins.attrNames themes);
      description = "Theme that provides the fish configuration";
    };
  };

  config = lib.mkIf cfg.enable {
    programs = lib.mkMerge [
      {
        fish = {
          enable = true;
          functions.fish_greeting = "";
          # kitty keeps its scrollback on a plain clear.
          shellAliases = lib.genAttrs [
            "clear"
            "celar"
            "claer"
          ] (_: "printf '\\033[2J\\033[3J\\033[1;1H'");
        };
      }
      # Attribute names are collected even when disabled, while the theme is unset.
      (lib.optionalAttrs cfg.enable theme.programs)
    ];
    home.packages = theme.packages;
  };
}
