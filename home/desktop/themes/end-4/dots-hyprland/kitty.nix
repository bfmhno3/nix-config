{ pkgs }:
let
  search = "launch --location=hsplit --allow-remote-control kitty +kitten ${pkgs.illogical-impulse}/share/illogical-impulse/kitty/search.py @active-kitty-window-id";
in
{
  settings = {
    font_family = ''family="Maple Mono NF CN" features="+calt"'';
    font_size = "11.0";
    disable_ligatures = "never";
    cursor_shape = "beam";
    # Matches the foot padding.
    window_margin_width = "21.75";
  };
  keybindings = import ./kitty-keys.nix // {
    "ctrl+f" = search;
    "kitty_mod+f" = search;
  };
}
