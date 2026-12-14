{
  config,
  lib,
  inputs,
  osConfig,
  ...
}:
let
  cfg = config.myHome.desktop.niri.components.portal;
  theme = "ech678/Nyxuri";
  src = "${inputs.nyxuri}/plugins/xdg-desktop-portal";
  luciole = config.myHome.apps.luciole.enable;
  route =
    file:
    let
      upstream = builtins.readFile "${src}/${file}";
      gnome = "org.freedesktop.impl.portal.FileChooser=gnome;gtk;";
    in
    if luciole then
      assert lib.assertMsg (lib.hasInfix gnome upstream)
        "Nyxuri ${file} FileChooser route changed upstream; review portal.nix";
      {
        text =
          lib.replaceStrings [ gnome ] [ "org.freedesktop.impl.portal.FileChooser=luciole;gtk;" ]
            upstream;
      }
    else
      { source = "${src}/${file}"; };
in
{
  options.myHome.desktop.niri.components.portal = {
    enable = lib.mkEnableOption "Nyxuri XDG desktop portal routing";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    assertions = [
      {
        assertion = !luciole || osConfig.mySystem.desktop.luciole.enable;
        message = "Nyxuri Luciole FileChooser requires mySystem.desktop.luciole.enable";
      }
    ];
    xdg.configFile = {
      "xdg-desktop-portal/portals.conf" = route "portals.conf";
      "xdg-desktop-portal/niri-portals.conf" = route "niri-portals.conf";
    };
  };
}
