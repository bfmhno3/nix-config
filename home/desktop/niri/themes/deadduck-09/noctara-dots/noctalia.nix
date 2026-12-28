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
  # Positions are laid out on a 1920x1200 logical canvas.
  widget =
    settings:
    {
      placement_width = 1920.0;
      placement_height = 1200.0;
      rotation = 0.0;
    }
    // settings;
in
{
  backdrop = {
    enabled = true;
    blur_intensity = 0.5;
    tint_intensity = 0.3;
  };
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
  control_center = {
    show_session_button = false;
    show_shortcut_labels = false;
    sidebar = "compact";
    sidebar_section = "none";
    width = 700;
    shortcuts = map (type: { inherit type; }) [
      "wifi"
      "bluetooth"
      "caffeine"
      "nightlight"
      "dark_mode"
    ];
  };
  desktop_widgets = {
    enabled = true;
    schema_version = 2;
    widget_order = [
      "noctara-visualizer"
      "noctara-clock"
      "noctara-weather"
    ];
    widget = {
      noctara-visualizer = widget {
        type = "audio_visualizer";
        cx = 977.0;
        cy = 950.0;
        box_width = 1886.0;
        box_height = 500.0;
        settings = {
          background = false;
          bands = 56;
          centered = false;
          color_1 = "primary";
          color_2 = "primary";
          mirrored = true;
          show_wave = false;
          show_when_idle = true;
        };
      };
      noctara-clock = widget {
        type = "clock";
        cx = 1545.0;
        cy = 230.0;
        box_width = 660.0;
        box_height = 300.0;
        settings = {
          background = false;
          center_text = true;
          clock_style = "digital";
          color = "secondary";
          font_family = "Minecraft";
        };
      };
      noctara-weather = widget {
        type = "weather";
        cx = 1545.0;
        cy = 420.0;
        box_width = 400.0;
        box_height = 80.0;
        settings = {
          background = false;
          font_family = "Minecraft";
        };
      };
    };
  };
  dock.enabled = false;
  # The weather widget needs a position.
  location.auto_locate = true;
  lockscreen = {
    blur_intensity = 0.5;
    tint_color = "surface";
    tint_intensity = 0.64;
    transition = [ "crt" ];
    transition_duration = 600.0;
  };
  notification = {
    background_opacity = 0.97;
    border = true;
    colorize_icons = true;
    position = "top_right";
  };
  osd = {
    background_opacity = 0.97;
    border = true;
    orientation = "vertical";
    position = "top_right";
    position_vertical = "top_right";
    kinds.media = false;
  };
  shell = {
    app_icon_color = "#FFFFFF";
    button_borders = true;
    card_borders = true;
    circular_avatar = false;
    corner_radius_scale = 0.0;
    font_family = "JetBrains Mono";
    input_borders = true;
    password_style = "random";
    popup_borders = true;
    popup_shadows = true;
    show_close_buttons = false;
    launcher = {
      categories = false;
      colorize_icons = true;
      layout = "simple";
      search_position = "bottom";
      show_app_actions = false;
      show_session_button = false;
      show_settings_button = false;
      width = 610;
    };
    panel = {
      borders = false;
      clipboard_placement = "floating";
      clipboard_position = "top_center";
      control_center_placement = "floating";
      control_center_position = "auto";
      floating_offset = 8;
      launcher_placement = "floating";
      launcher_position = "top_center";
      open_near_click_control_center = true;
      session_placement = "floating";
      session_position = "top_center";
      shadow = true;
      transparency_mode = "solid";
      wallpaper_placement = "floating";
      wallpaper_position = "bottom_center";
    };
    session = {
      grid = true;
      grid_columns = 5;
      show_shortcuts = false;
    };
    shadow = {
      alpha = 1.0;
      direction = "center";
    };
    window_switcher = {
      colorize_icons = true;
      current_workspace_only = true;
      style = "carousel";
    };
  };
  theme = {
    mode = "dark";
    source = "wallpaper";
    wallpaper_scheme = "m3-content";
  };
  wallpaper = {
    fill_color = "primary";
    fill_mode = "crop";
    transition = [ "melt" ];
    transition_duration = 900;
  };
  weather = {
    enabled = true;
    unit = "metric";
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
