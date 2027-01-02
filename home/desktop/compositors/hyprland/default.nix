{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.compositors.hyprland;
  themes = lib.filterAttrs (_: theme: theme ? hyprland) (import ../../themes);
  theme = themes.${cfg.theme}.hyprland {
    inherit lib pkgs;
    inherit (cfg) apps;
  };
in
{
  imports = [ ./portal.nix ];

  options.myHome.desktop.compositors.hyprland = {
    enable = lib.mkEnableOption "themed Hyprland configuration";
    theme = lib.mkOption {
      type = lib.types.enum (builtins.attrNames themes);
      description = "Theme that provides the Hyprland configuration";
    };
    monitorConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Host-specific Hyprland monitor configuration";
    };
    apps =
      lib.genAttrs
        [
          "terminal"
          "fileManager"
          "browser"
          "codeEditor"
          "officeSoftware"
          "textEditor"
          "volumeMixer"
          "settings"
          "taskManager"
        ]
        (
          name:
          lib.mkOption {
            type = lib.types.str;
            default = theme.apps.${name};
            defaultText = lib.literalMD "the command of the selected theme";
            description = "Shell command that opens the ${name} application";
          }
        );
  };

  config = lib.mkIf cfg.enable {
    wayland.windowManager.hyprland = {
      enable = true;
      # Keeps the compositor and hyprctl on the version of the NixOS session.
      package = osConfig.programs.hyprland.package;
      portalPackage = null;
      configType = "lua";
      # Shells and the systemd user services launch applications, so they need the session PATH.
      systemd.variables = [ "--all" ];
      settings = theme.settings // {
        config = lib.mapAttrsRecursive (_: lib.mkDefault) theme.settings.config;
      };
      inherit (theme) submaps;
      extraConfig = cfg.monitorConfig;
    };
    home.packages = theme.packages;
  };
}
