{ config, lib, ... }:
let
  cfg = config.myHome.desktop.niri;
  inputMethod = config.myHome.desktop.common.inputMethod;
  component = {
    enable = lib.mkDefault true;
    theme = lib.mkDefault cfg.themes;
  };
in
{
  options.myHome.desktop.niri = {
    enable = lib.mkEnableOption "Niri user environment";
    monitorConfig = lib.mkOption {
      type = lib.types.nullOr lib.types.lines;
      default = null;
      description = "Host default niri outputs; ~/.config/niri/monitor.kdl takes precedence";
    };
    themes = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (builtins.attrValues (import ./themes/names.nix)));
      default = null;
      description = "Niri desktop theme composition";
    };
  };

  config = lib.mkIf (cfg.enable && cfg.themes != null) {
    myHome.desktop.niri.components = {
      niri = component;
      noctalia = component;
      kitty = component;
      fish = component;
      fastfetch = component;
      zed = component;
      portal = component;
      wallpapers = component;
      nyxmellow = {
        enable = lib.mkDefault (inputMethod.enable && inputMethod.theme == null);
        theme = lib.mkDefault cfg.themes;
      };
    };

    myHome.core.starship = component;
  };
}
