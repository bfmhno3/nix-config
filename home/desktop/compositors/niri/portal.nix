{
  config,
  lib,
  osConfig,
  ...
}:
let
  luciole = config.myHome.apps.luciole.enable;
in
{
  config = lib.mkIf config.myHome.desktop.compositors.niri.enable {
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
