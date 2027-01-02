let
  group = id: members: {
    inherit id members;
    accordion = false;
    accordion_direction = "end";
    border_width = 1.0;
    enabled = true;
    fill = "surface_container";
    opacity = 0.0;
    padding = 7.0;
    radius = 0.0;
  };
in
{
  bar = {
    order = [ "Utils" ];
    Utils = {
      background_opacity = 1.0;
      capsule = false;
      capsule_group = [
        (group "g1" [
          "tray"
          "notifications"
          "battery"
          "session"
        ])
        (group "g2" [
          "audio_visualizer"
          "media"
        ])
      ];
      capsule_padding = 7.0;
      capsule_radius = 0.0;
      capsule_thickness = 0.9;
      center = [ "clock" ];
      color = "primary";
      concave_edge_corners = false;
      contact_shadow = true;
      enabled = true;
      end = [
        "group:g2"
        "group:g1"
      ];
      font_family = "Minecraft";
      font_weight = 500;
      icon_color = "#FFFFFF";
      margin_edge = 0;
      margin_ends = 0;
      padding = 13;
      panel_overlap = 1;
      position = "left";
      radius = 0;
      reserve_space = true;
      scale = 0.95;
      shadow = true;
      start = [
        "workspaces"
        "sysmon"
      ];
      thickness = 34;
      widget_spacing = 11;
    };
  };
  widget = {
    audio_visualizer = {
      type = "audio_visualizer";
      bands = 128;
      capsule = true;
      capsule_radius = 0;
      width = 95;
    };
    battery = {
      type = "battery";
      capsule = true;
      display_mode = "graphic";
      show_label = false;
    };
    clock = {
      type = "clock";
      capsule_padding = 8;
      color = "#FFFFFF";
      font_scale = 1.09;
      format = "{:%H:%M -- :%a}";
      tooltip_format = "{:%a %d %b}";
    };
    media = {
      type = "media";
      art_size = 31;
      capsule = true;
      capsule_radius = 0;
      hide_artist = true;
      hide_when_no_media = true;
      max_length = 152;
      min_length = 59;
      rotate_album_art = true;
      title_scroll = "on_hover";
    };
    notifications = {
      type = "notifications";
      capsule = true;
      capsule_radius = 0;
    };
    session = {
      type = "session";
      capsule = true;
      capsule_radius = 0;
      color = "#FF000C";
      glyph = "power";
      icon_color = "#FF000C";
    };
    sysmon = {
      type = "sysmon";
      capsule_radius = 0;
      stat = "cpu_temp";
    };
    tray = {
      type = "tray";
      colorize_icons = true;
      drawer = true;
    };
    workspaces = {
      type = "workspaces";
      capsule = true;
      capsule_border_width = 0.0;
      capsule_opacity = 0.0;
      colorize_icons = true;
      style = "minimal";
    };
  };
}
