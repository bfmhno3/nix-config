{ config, lib, ... }:
let
  inherit (config.myHome.desktop.hyprland.components) hypridle hyprlock quickshell;
  cfg = hypridle;
  theme = "end-4/dots-hyprland";
  uses = component: component.enable && component.theme == theme;
  # `qs ipc` fails when the shell is not running.
  lockCommands =
    lib.optional (uses quickshell) "qs -c ii ipc call lock activate"
    ++ lib.optional (uses hyprlock) "pidof hyprlock || hyprlock";
in
{
  options.myHome.desktop.hyprland.components.hypridle = {
    enable = lib.mkEnableOption "Illogical Impulse idle and lock timeouts";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (uses cfg) {
    assertions = [
      {
        assertion = lockCommands != [ ];
        message = "myHome.desktop.hyprland.components.hypridle requires components.quickshell or components.hyprlock";
      }
    ];
    services.hypridle = {
      enable = true;
      settings = {
        general = lib.mapAttrs (_: lib.mkDefault) {
          lock_cmd = lib.concatStringsSep " || " lockCommands;
          before_sleep_cmd = "loginctl lock-session";
          after_sleep_cmd = "hyprctl dispatch 'hl.dsp.global(\"quickshell:lockFocus\")'";
          inhibit_sleep = 3;
        };
        listener = lib.mkDefault [
          {
            timeout = 300;
            on-timeout = "loginctl lock-session";
          }
          {
            timeout = 600;
            on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"disable\" })'";
            on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
          }
          {
            timeout = 900;
            on-timeout = "systemctl suspend || loginctl suspend";
          }
        ];
      };
    };
    # Replaces the regular file left by the former activation script.
    xdg.configFile."hypr/hypridle.conf".force = true;
  };
}
