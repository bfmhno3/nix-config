{
  config,
  lib,
  osConfig,
  ...
}:
let
  cfg = config.myHome.desktop.niri.components.portal;
  themes = import ../themes/names.nix;
  luciole = config.myHome.apps.luciole.enable;
in
{
  options.myHome.desktop.niri.components.portal = {
    enable = lib.mkEnableOption "niri XDG desktop portal routing";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (builtins.attrValues themes));
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme != null) {
    assertions = [
      {
        assertion = !luciole || osConfig.mySystem.desktop.luciole.enable;
        message = "niri Luciole FileChooser requires mySystem.desktop.luciole.enable";
      }
    ];
    # Home Manager's xdg.portal would hide the portals installed by NixOS, so only the routing is written here.
    xdg.configFile."xdg-desktop-portal/niri-portals.conf".text = lib.generators.toINI { } {
      preferred = {
        default = "gnome;gtk;";
        "org.freedesktop.impl.portal.Settings" = "gtk;";
        "org.freedesktop.impl.portal.Access" = "gtk;";
        "org.freedesktop.impl.portal.Notification" = "gtk;";
        "org.freedesktop.impl.portal.FileChooser" = if luciole then "luciole;gtk;" else "gnome;gtk;";
        "org.freedesktop.impl.portal.Secret" = "gnome-keyring;";
      };
    };
  };
}
