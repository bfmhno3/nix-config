{
  config,
  lib,
  ...
}:
let
  cfg = config.myHome.desktop.niri;
  inputMethod = config.myHome.desktop.common.inputMethod;
  theme = "ech678/Nyxuri";
  component = {
    enable = lib.mkDefault true;
    theme = lib.mkDefault theme;
  };
in
{
  config = lib.mkIf (cfg.enable && cfg.themes == theme) {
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
        theme = lib.mkDefault theme;
      };
    };

    myHome.core.starship = component;
  };
}
