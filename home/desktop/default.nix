{ config, lib, ... }:
let
  cfg = config.myHome.desktop;
  themes = import ./themes;
  theme = themes.${toString cfg.theme} or { };
  component =
    name:
    lib.mkIf (theme ? ${name}) {
      enable = lib.mkDefault true;
      theme = lib.mkDefault cfg.theme;
    };
  components = names: lib.genAttrs names component;
  inherit (cfg.compositors) hyprland niri;
  inherit (cfg.shells) illogicalImpulse noctalia;
in
{
  options.myHome.desktop.theme = lib.mkOption {
    type = lib.types.nullOr (lib.types.enum (builtins.attrNames themes));
    default = null;
    description = "Desktop theme; selects the compositor, shell and programs it provides, each of which can be overridden";
  };

  config = {
    myHome = {
      desktop = {
        compositors = components [
          "hyprland"
          "niri"
        ];
        shells = components [
          "illogicalImpulse"
          "noctalia"
        ];
        programs = components [
          "fastfetch"
          "fish"
          "foot"
          "kitty"
          "zed"
        ];
      };
      core.starship = component "starship";
    };

    assertions = [
      {
        assertion = !(noctalia.enable && illogicalImpulse.enable);
        message = "myHome.desktop.shells.noctalia and myHome.desktop.shells.illogicalImpulse both render the GTK and terminal colors";
      }
      {
        assertion = noctalia.enable -> niri.enable;
        message = "myHome.desktop.shells.noctalia requires myHome.desktop.compositors.niri";
      }
      {
        assertion = illogicalImpulse.enable -> hyprland.enable;
        message = "myHome.desktop.shells.illogicalImpulse requires myHome.desktop.compositors.hyprland";
      }
    ];
  };
}
