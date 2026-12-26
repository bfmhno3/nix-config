{
  config,
  lib,
  ...
}:
let
  cfg = config.myHome.desktop.hyprland;
  theme = "end-4/dots-hyprland";
  component = {
    enable = lib.mkDefault true;
    theme = lib.mkDefault theme;
  };
in
{
  config = lib.mkIf (cfg.enable && cfg.themes == theme) {
    myHome.desktop.hyprland.components = {
      hyprland = component;
      quickshell = component;
      matugen = component;
      kde = component;
      kitty = component;
      fish = component;
      fuzzel = component;
      wlogout = component;
      hypridle = component;
      hyprlock = component;
      portal = component;
      konsole = component;
    };

    myHome.core.starship = component;
    myHome.desktop.terminals.foot = component;
  };
}
