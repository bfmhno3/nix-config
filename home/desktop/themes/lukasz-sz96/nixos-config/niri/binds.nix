{
  lib,
  fileManager,
}:
let
  keys = {
    left = [
      "Left"
      "H"
    ];
    down = [
      "Down"
      "J"
    ];
    up = [
      "Up"
      "K"
    ];
    right = [
      "Right"
      "L"
    ];
  };
  directional =
    modifier:
    lib.concatMapAttrs (
      direction: action:
      lib.genAttrs (map (key: "${modifier}+${key}") keys.${direction}) (_: {
        ${action} = { };
      })
    );
  workspaces =
    modifier: action:
    lib.listToAttrs (
      map (number: lib.nameValuePair "${modifier}+${toString number}" { ${action} = number; }) (
        lib.range 1 9
      )
    );
  slow = action: {
    _props.cooldown-ms = 150;
    ${action} = { };
  };
  terminal = command: {
    spawn = [
      "kitty"
      "-e"
      command
    ];
  };
in
{
  "Mod+Return".spawn = "kitty";
  "Mod+T".spawn = "kitty";
  "Mod+B".spawn = "google-chrome-stable";
  "Mod+Shift+B".spawn = [
    "google-chrome-stable"
    "--incognito"
  ];
  "Mod+E".spawn = fileManager;
  "Mod+Shift+G" = terminal "lazygit";
  "Mod+Shift+M" = terminal "btop";

  "Mod+Shift+Slash".show-hotkey-overlay = { };

  "Mod+Q".close-window = { };
  "Mod+Home".focus-column-first = { };
  "Mod+End".focus-column-last = { };
  "Mod+Ctrl+Home".move-column-to-first = { };
  "Mod+Ctrl+End".move-column-to-last = { };
  "Mod+Page_Down".focus-workspace-down = { };
  "Mod+Page_Up".focus-workspace-up = { };
  "Mod+U".focus-workspace-down = { };
  "Mod+I".focus-workspace-up = { };
  "Mod+Ctrl+Page_Down".move-column-to-workspace-down = { };
  "Mod+Ctrl+Page_Up".move-column-to-workspace-up = { };
  "Mod+Ctrl+U".move-column-to-workspace-down = { };
  "Mod+Ctrl+I".move-column-to-workspace-up = { };
  "Mod+Shift+Page_Down".move-workspace-down = { };
  "Mod+Shift+Page_Up".move-workspace-up = { };
  "Mod+Shift+U".move-workspace-down = { };
  "Mod+Shift+I".move-workspace-up = { };
  "Mod+Tab".focus-workspace-previous = { };

  "Mod+BracketLeft".consume-or-expel-window-left = { };
  "Mod+BracketRight".consume-or-expel-window-right = { };
  "Mod+Shift+Comma".consume-window-into-column = { };
  "Mod+Period".expel-window-from-column = { };
  "Mod+R".switch-preset-column-width = { };
  "Mod+Shift+R".switch-preset-column-width-back = { };
  "Mod+Minus".set-column-width = "-10%";
  "Mod+Equal".set-column-width = "+10%";
  "Mod+Shift+Minus".set-window-height = "-10%";
  "Mod+Shift+Equal".set-window-height = "+10%";
  "Mod+C".center-column = { };
  "Mod+Ctrl+C".center-visible-columns = { };
  "Mod+M".maximize-column = { };
  "Mod+F".maximize-column = { };
  "Mod+Ctrl+F".expand-column-to-available-width = { };
  "Mod+Shift+F".fullscreen-window = { };
  "Mod+V".toggle-window-floating = { };
  "Mod+Shift+V".switch-focus-between-floating-and-tiling = { };
  "Mod+W".toggle-column-tabbed-display = { };
  "Mod+O" = {
    _props.repeat = false;
    toggle-overview = { };
  };
  Print.screenshot = { };
  "Ctrl+Print".screenshot-screen = { };
  "Alt+Print".screenshot-window = { };
  "Mod+Escape" = {
    _props.allow-inhibiting = false;
    toggle-keyboard-shortcuts-inhibit = { };
  };
  "Mod+Shift+E".quit = { };
  "Ctrl+Alt+Delete".quit = { };
  "Mod+Shift+P".power-off-monitors = { };

  "Mod+WheelScrollDown" = slow "focus-workspace-down";
  "Mod+WheelScrollUp" = slow "focus-workspace-up";
  "Mod+WheelScrollRight".focus-column-right = { };
  "Mod+WheelScrollLeft".focus-column-left = { };
  "Mod+Ctrl+WheelScrollDown" = slow "move-column-to-workspace-down";
  "Mod+Ctrl+WheelScrollUp" = slow "move-column-to-workspace-up";
  "Mod+Ctrl+WheelScrollRight".move-column-right = { };
  "Mod+Ctrl+WheelScrollLeft".move-column-left = { };
}
// directional "Mod" {
  left = "focus-column-left";
  down = "focus-window-down";
  up = "focus-window-up";
  right = "focus-column-right";
}
// directional "Mod+Ctrl" {
  left = "move-column-left";
  down = "move-window-down";
  up = "move-window-up";
  right = "move-column-right";
}
// directional "Mod+Shift" {
  left = "focus-monitor-left";
  down = "focus-monitor-down";
  up = "focus-monitor-up";
  right = "focus-monitor-right";
}
// directional "Mod+Shift+Ctrl" {
  left = "move-column-to-monitor-left";
  down = "move-column-to-monitor-down";
  up = "move-column-to-monitor-up";
  right = "move-column-to-monitor-right";
}
// workspaces "Mod" "focus-workspace"
// workspaces "Mod+Ctrl" "move-column-to-workspace"
