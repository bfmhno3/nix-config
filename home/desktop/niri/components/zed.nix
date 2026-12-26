{ config, lib, ... }:
let
  cfg = config.myHome.desktop.niri.components.zed;
  theme = "ech678/Nyxuri";
  settings = import ../themes/ech678/nyxuri/zed.nix;
in
{
  options.myHome.desktop.niri.components.zed = {
    enable = lib.mkEnableOption "Nyxuri Zed configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    programs.zed-editor = {
      enable = true;
      package = lib.mkIf config.myHome.apps.productivity.enable null;
      userSettings = lib.mapAttrsRecursive (_: lib.mkDefault) settings.userSettings;
      inherit (settings) userKeymaps;
    };
  };
}
