{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mySystem.desktop.hyprland;
  username = config.mySystem.core.base.username;
in
{
  options.mySystem.desktop.hyprland.enable = lib.mkEnableOption "Hyprland desktop";

  config = lib.mkIf cfg.enable {
    programs.hyprland = {
      enable = true;
      withUWSM = false;
      xwayland.enable = true;
    };
    services = {
      xserver = {
        enable = true;
        xkb = {
          layout = "cn";
          variant = "";
        };
      };
      displayManager.defaultSession = "hyprland";
      # Quickshell reads the location for weather.
      geoclue2.enable = true;
    };
    hardware.i2c.enable = true;
    programs.ydotool.enable = true;
    users.users.${username}.extraGroups = [
      "video"
      "input"
      "i2c"
      config.programs.ydotool.group
    ];
    # The end-4 portals.conf routes FileChooser to the KDE portal.
    xdg.portal.extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
    security.pam.services.hyprlock = { };
  };
}
