{
  backdrop = {
    enabled = true;
    blur_intensity = 0.85;
    tint_intensity = 0.45;
  };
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
  notification.background_opacity = 0.78;
  osd.background_opacity = 0.78;
  shell = {
    corner_radius_scale = 1.25;
    font_family = "Noto Sans CJK SC";
    panel = {
      borders = true;
      clipboard_placement = "floating";
      clipboard_position = "center";
      control_center_placement = "attached";
      launcher_placement = "floating";
      launcher_position = "center";
      session_placement = "attached";
      shadow = true;
      transparency_mode = "glass";
      wallpaper_placement = "attached";
    };
    shadow = {
      alpha = 0.52;
      direction = "down";
    };
  };
  theme = {
    mode = "dark";
    source = "wallpaper";
    wallpaper_scheme = "m3-tonal-spot";
  };
  wallpaper = {
    edge_smoothness = 0.3;
    fill_mode = "crop";
    transition = [
      "fade"
      "wipe"
      "disc"
      "stripes"
      "zoom"
      "honeycomb"
    ];
    transition_duration = 1500;
  };
  widget.workspaces = {
    type = "workspaces";
    style = "minimal";
  };
}
