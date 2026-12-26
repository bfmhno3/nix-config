{ config, lib, ... }:
let
  cfg = config.myHome.desktop.hyprland.components.portal;
  theme = "end-4/dots-hyprland";
in
{
  options.myHome.desktop.hyprland.components.portal = {
    enable = lib.mkEnableOption "Illogical Impulse XDG desktop portal routing";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    # Home Manager's xdg.portal would hide the portals installed by NixOS, so only the routing is written here.
    xdg.configFile."xdg-desktop-portal/hyprland-portals.conf".text = lib.generators.toINI { } {
      preferred = {
        default = "hyprland;gtk";
        "org.freedesktop.impl.portal.FileChooser" = "kde";
      };
    };
  };
}
