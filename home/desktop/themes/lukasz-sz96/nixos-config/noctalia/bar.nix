{
  bar = {
    order = [ "default" ];
    default = {
      background_opacity = 0.58;
      radius = 18;
      margin_ends = 300;
      margin_edge = 10;
      shadow = true;
      start = [
        "launcher"
        "wallpaper"
        "workspaces"
        "active_window"
      ];
      center = [ "clock" ];
      end = [
        "media"
        "tray"
        "notifications"
        "clipboard"
        "network"
        "bluetooth"
        "volume"
        "brightness"
        "battery"
        "screenshot"
        "theme_mode"
        "control-center"
        "session"
      ];
    };
  };
  widget.workspaces = {
    type = "workspaces";
    style = "minimal";
  };
}
