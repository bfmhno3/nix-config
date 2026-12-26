{ config, lib, ... }:
let
  cfg = config.myHome.desktop.niri.components.fastfetch;
  theme = "ech678/Nyxuri";
in
{
  options.myHome.desktop.niri.components.fastfetch = {
    enable = lib.mkEnableOption "Nyxuri fastfetch configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    programs.fastfetch = {
      enable = true;
      package = lib.mkIf config.myHome.core.packages.enable null;
      settings = import ../themes/ech678/nyxuri/fastfetch.nix;
    };
  };
}
