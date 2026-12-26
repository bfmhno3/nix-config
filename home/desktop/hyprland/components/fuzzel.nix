{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.hyprland.components.fuzzel;
  theme = "end-4/dots-hyprland";
  share = "${pkgs.illogical-impulse}/share/illogical-impulse";
  palette = "${config.xdg.stateHome}/quickshell/user/generated/fuzzel_theme.ini";
in
{
  options.myHome.desktop.hyprland.components.fuzzel = {
    enable = lib.mkEnableOption "Illogical Impulse fuzzel configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    programs.fuzzel = {
      enable = true;
      settings = lib.mapAttrsRecursive (_: lib.mkDefault) {
        main = {
          include = palette;
          font = "Google Sans Flex:weight=medium";
          terminal = "kitty -1";
          prompt = ''">>  "'';
          layer = "overlay";
        };
        border = {
          radius = 17;
          width = 1;
        };
        dmenu.exit-immediately-if-empty = "yes";
      };
    };
    myHome.desktop.hyprland.components.matugen.templates.fuzzel = {
      input = "${share}/templates/fuzzel/fuzzel_theme.ini";
      output = palette;
      seed = "${share}/seeds/fuzzel_theme.ini";
    };
  };
}
