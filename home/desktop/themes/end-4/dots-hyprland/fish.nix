{ lib, ... }:
{
  programs = {
    fish = {
      functions.starship_transient_prompt_func = "starship module character";
      interactiveShellInit = ''
        if test "$TERM" != linux
          alias ls 'eza --icons=auto'
        end
        if test "$TERM" = xterm-kitty
          alias ssh 'kitten ssh'
        end
      '';
    };
    starship.enableTransience = lib.mkDefault true;
    eza.enable = lib.mkDefault true;
  };
  packages = [ ];
}
