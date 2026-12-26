{ config, lib, ... }:
let
  cfg = config.myHome.desktop.hyprland.components.fish;
  theme = "end-4/dots-hyprland";
  sequences = "${config.xdg.stateHome}/quickshell/user/generated/terminal/sequences.txt";
in
{
  options.myHome.desktop.hyprland.components.fish = {
    enable = lib.mkEnableOption "Illogical Impulse fish configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    programs.fish = {
      enable = true;
      functions = {
        fish_greeting = "";
        starship_transient_prompt_func = "starship module character";
      };
      # kitty keeps its scrollback on a plain clear.
      shellAliases = {
        q = "qs -c ii";
      }
      // lib.genAttrs [
        "clear"
        "celar"
        "claer"
      ] (_: "printf '\\033[2J\\033[3J\\033[1;1H'");
      interactiveShellInit = ''
        # applycolor.sh renders the palette at runtime.
        test -f ${sequences}; and cat ${sequences}
        if test "$TERM" != linux
          alias ls 'eza --icons=auto'
        end
        if test "$TERM" = xterm-kitty
          alias ssh 'kitten ssh'
        end
      '';
    };
    programs.starship.enableTransience = lib.mkDefault true;
    programs.eza.enable = lib.mkDefault true;
  };
}
