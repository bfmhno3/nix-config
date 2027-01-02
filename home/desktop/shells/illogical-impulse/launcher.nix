{
  config,
  lib,
  pkgs,
  ...
}:
let
  share = "${pkgs.illogical-impulse}/share/illogical-impulse";
  palette = "${config.xdg.stateHome}/quickshell/user/generated/fuzzel_theme.ini";
in
{
  config = lib.mkIf config.myHome.desktop.shells.illogicalImpulse.enable {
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
    myHome.desktop.shells.illogicalImpulse.templates.fuzzel = {
      input = "${share}/templates/fuzzel/fuzzel_theme.ini";
      output = palette;
      seed = "${share}/seeds/fuzzel_theme.ini";
    };
  };
}
