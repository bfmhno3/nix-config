{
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
}
