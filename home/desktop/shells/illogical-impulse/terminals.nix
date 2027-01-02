{ config, lib, ... }:
let
  generated = "${config.xdg.stateHome}/quickshell/user/generated/terminal";
  inherit (config.myHome.desktop.programs) fish kitty;
in
{
  config = lib.mkIf config.myHome.desktop.shells.illogicalImpulse.enable {
    # applycolor.sh renders both palettes at runtime.
    programs.kitty.extraConfig = lib.mkIf kitty.enable "include ${generated}/kitty-theme.conf";
    programs.fish = lib.mkIf fish.enable {
      shellAliases.q = "qs -c ii";
      interactiveShellInit = lib.mkBefore ''
        # applycolor.sh renders the palette at runtime.
        test -f ${generated}/sequences.txt; and cat ${generated}/sequences.txt
      '';
    };
  };
}
