{ config, lib, ... }:
{
  config = lib.mkIf config.myHome.desktop.compositors.hyprland.enable {
    # Home Manager's xdg.portal would hide the portals installed by NixOS, so only the routing is written here.
    xdg.configFile."xdg-desktop-portal/hyprland-portals.conf".text = lib.generators.toINI { } {
      preferred = {
        default = "hyprland;gtk";
        "org.freedesktop.impl.portal.FileChooser" = "kde";
      };
    };
  };
}
