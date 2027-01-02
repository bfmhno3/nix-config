{
  lib,
  pkgs,
  fileManager,
}:
{
  "Mod+E".spawn = fileManager;
  "Mod+Grave".spawn = import ./scratchpad.nix { inherit lib pkgs; };
  "Mod+Tab" = {
    _props.repeat = false;
    toggle-overview = { };
  };
  "Mod+Q".close-window = { };
  "Mod+Shift+Q".quit = { };
  "Mod+Shift+R".spawn = [
    "niri"
    "msg"
    "action"
    "load-config-file"
  ];
  "Mod+Slash".show-hotkey-overlay = { };
  "Mod+Return".spawn = "kitty";
  "Mod+Left".focus-column-or-monitor-left = { };
  "Mod+Right".focus-column-or-monitor-right = { };
  "Mod+Down".focus-window-or-workspace-down = { };
  "Mod+Up".focus-window-or-workspace-up = { };
  "Mod+Z".focus-column-left = { };
  "Mod+C".focus-column-right = { };
  "Mod+Ctrl+Left".move-column-left-or-to-monitor-left = { };
  "Mod+Ctrl+Right".move-column-right-or-to-monitor-right = { };
  "Mod+Ctrl+Down".move-window-down-or-to-workspace-down = { };
  "Mod+Ctrl+Up".move-window-up-or-to-workspace-up = { };
  "Mod+Shift+Left".move-column-left = { };
  "Mod+Shift+Right".move-column-right = { };
  "Mod+Shift+Down".move-window-down = { };
  "Mod+Shift+Up".move-window-up = { };
  "Mod+D".focus-workspace-down = { };
  "Mod+U".focus-workspace-up = { };
  "Mod+Shift+Ctrl+Left".move-column-to-monitor-left = { };
  "Mod+Shift+Ctrl+Right".move-column-to-monitor-right = { };
  "Mod+Shift+Ctrl+Down".move-column-to-monitor-down = { };
  "Mod+Shift+Ctrl+Up".move-column-to-monitor-up = { };
  "Mod+T".toggle-window-floating = { };
  "Mod+Shift+T".switch-focus-between-floating-and-tiling = { };
  "Mod+G".toggle-column-tabbed-display = { };
  "Mod+F".maximize-column = { };
  "Mod+Shift+F".fullscreen-window = { };
  "Mod+Space".switch-preset-column-width = { };
  "Mod+Minus".set-column-width = "-5%";
  "Mod+Equal".set-column-width = "+5%";
  "Mod+Shift+Equal".reset-window-height = { };
  "Mod+Comma".consume-window-into-column = { };
  "Mod+Period".expel-window-from-column = { };
  "Mod+1".focus-workspace = 1;
  "Mod+2".focus-workspace = 2;
  "Mod+3".focus-workspace = 3;
  "Mod+4".focus-workspace = 4;
  "Mod+5".focus-workspace = 5;
  "Mod+6".focus-workspace = 6;
  "Mod+7".focus-workspace = 7;
  "Mod+8".focus-workspace = 8;
  "Mod+9".focus-workspace = 9;
  "Mod+Shift+1".move-column-to-workspace = 1;
  "Mod+Shift+2".move-column-to-workspace = 2;
  "Mod+Shift+3".move-column-to-workspace = 3;
  "Mod+Shift+4".move-column-to-workspace = 4;
  "Mod+Shift+5".move-column-to-workspace = 5;
  "Mod+Shift+6".move-column-to-workspace = 6;
  "Mod+Shift+7".move-column-to-workspace = 7;
  "Mod+Shift+8".move-column-to-workspace = 8;
  "Mod+Shift+9".move-column-to-workspace = 9;
  "Mod+WheelScrollDown" = {
    _props.cooldown-ms = 150;
    focus-workspace-down = { };
  };
  "Mod+WheelScrollUp" = {
    _props.cooldown-ms = 150;
    focus-workspace-up = { };
  };
  "Mod+Ctrl+WheelScrollDown" = {
    _props.cooldown-ms = 150;
    move-column-to-workspace-down = { };
  };
  "Mod+Ctrl+WheelScrollUp" = {
    _props.cooldown-ms = 150;
    move-column-to-workspace-up = { };
  };
  "Mod+WheelScrollRight".focus-column-right = { };
  "Mod+WheelScrollLeft".focus-column-left = { };
  "Mod+Shift+WheelScrollDown".focus-column-right = { };
  "Mod+Shift+WheelScrollUp".focus-column-left = { };
  "Mod+Ctrl+WheelScrollRight".move-column-right = { };
  "Mod+Ctrl+WheelScrollLeft".move-column-left = { };
  "Mod+Ctrl+Shift+WheelScrollDown".move-column-right = { };
  "Mod+Ctrl+Shift+WheelScrollUp".move-column-left = { };
  XF86AudioRaiseVolume = {
    _props.allow-when-locked = true;
    spawn = [
      "wpctl"
      "set-volume"
      "@DEFAULT_AUDIO_SINK@"
      "5%+"
    ];
  };
  XF86AudioLowerVolume = {
    _props.allow-when-locked = true;
    spawn = [
      "wpctl"
      "set-volume"
      "@DEFAULT_AUDIO_SINK@"
      "5%-"
    ];
  };
  XF86AudioMute = {
    _props.allow-when-locked = true;
    spawn = [
      "wpctl"
      "set-mute"
      "@DEFAULT_AUDIO_SINK@"
      "toggle"
    ];
  };
  "Mod+Shift+S".screenshot = { };
  Print.screenshot = { };
  "Ctrl+Print".screenshot-screen = { };
  "Alt+Print".screenshot-window = { };
}
