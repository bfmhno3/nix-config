{ config, lib, ... }:
{
  config = lib.mkIf config.myHome.desktop.shells.illogicalImpulse.enable {
    services.hypridle = {
      enable = true;
      settings = {
        general = lib.mapAttrs (_: lib.mkDefault) {
          # `qs ipc` fails when the shell is not running.
          lock_cmd = "qs -c ii ipc call lock activate || pidof hyprlock || hyprlock";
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
