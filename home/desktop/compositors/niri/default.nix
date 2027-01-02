{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.compositors.niri;
  themes = lib.filterAttrs (_: theme: theme ? niri) (import ../../themes);
  luciole = config.myHome.apps.luciole.enable;
  configDir = "${config.xdg.configHome}/niri";
  mkRule = import ./rule.nix;
  theme = themes.${cfg.theme}.niri {
    inherit lib pkgs;
    inherit (cfg) effects glow layout;
    fileManager = if luciole then "luciole" else "nautilus";
  };
  commonSettings = {
    environment = {
      XDG_CURRENT_DESKTOP = "niri";
      XDG_SESSION_TYPE = "wayland";
      GTK_IM_MODULE = "";
      QT_QPA_PLATFORM = "wayland;xcb";
      QT_QPA_PLATFORMTHEME = "gtk3";
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
    };
    hotkey-overlay.skip-at-startup = { };
    prefer-no-csd = { };
    debug.honor-xdg-activation-with-invalid-serial = { };
    gestures.hot-corners.off = { };
  };
  # Application quirks that hold under every theme.
  appRules = [
    # CubeMX opens its project selectors as transient dialogs, which niri floats over the main window.
    {
      match = [
        {
          app-id = "^com-st-microxplorer-maingui-STM32CubeMX$";
          title = "^New Project";
        }
      ];
      open-floating = false;
    }
  ];
in
{
  imports = [ ./portal.nix ];

  options.myHome.desktop.compositors.niri = {
    enable = lib.mkEnableOption "themed niri configuration";
    theme = lib.mkOption {
      type = lib.types.enum (builtins.attrNames themes);
      description = "Theme that provides the niri configuration";
    };
    monitorConfig = lib.mkOption {
      type = lib.types.nullOr lib.types.lines;
      default = null;
      description = "Host default niri outputs; ~/.config/niri/monitor.kdl takes precedence";
    };
    effects = lib.mkOption {
      type = lib.types.enum [
        "default"
        "xray-blur"
      ];
      default = "default";
      description = "Nyxuri effects part";
    };
    glow = lib.mkOption {
      type = lib.types.enum [
        "default"
        "glow"
        "glow-material-you"
      ];
      default = "default";
      description = "Nyxuri focus ring and glow part";
    };
    layout = lib.mkOption {
      type = lib.types.enum [
        "compact"
        "expressive"
      ];
      default = "expressive";
      description = "Nyxuri layout part";
    };
  };

  config = lib.mkIf cfg.enable {
    # The NixOS module already installs the session units, portals, and xwayland-satellite.
    wayland.windowManager.niri = {
      enable = true;
      systemd.enable = false;
      portalPackage = null;
      xwaylandSatellitePackage = null;
      settings = lib.mkMerge [
        (lib.mapAttrsRecursive (_: lib.mkDefault) (commonSettings // theme.settings))
        {
          # Integrations add their nodes between the global defaults and the application rules.
          _children = lib.mkMerge [
            (lib.mkBefore theme.globals)
            (lib.mkAfter (map (mkRule "window-rule") (theme.rules ++ appRules)))
          ];
          binds = lib.mapAttrs (_: lib.mkDefault) theme.binds;
          screenshot-path = lib.mkDefault "${config.xdg.userDirs.pictures}/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";
        }
      ];
      extraConfig = lib.mkMerge [
        # Saved by nwg-displays. niri uses the first block per output, so this precedes the host default.
        ''include optional=true "${configDir}/monitor.kdl"''
        (lib.mkIf (cfg.monitorConfig != null) cfg.monitorConfig)
      ];
    };
    # Replaces the regular file left by the reconciled configuration.
    xdg.configFile."niri/config.kdl".force = true;
    xdg.terminal-exec = lib.mkIf config.myHome.desktop.programs.kitty.enable {
      enable = true;
      settings.default = [ "kitty.desktop" ];
    };

    home.packages =
      with pkgs;
      [
        wireplumber
        wl-clipboard
        mission-center
        nwg-displays
        adwaita-icon-theme
      ]
      ++ lib.optional (!luciole) nautilus
      ++ theme.packages;
  };
}
