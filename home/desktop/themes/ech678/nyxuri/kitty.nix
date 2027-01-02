_: {
  font = {
    name = "JetBrains Mono";
    size = 12;
  };
  shellIntegration.mode = "no-cursor";
  settings = {
    window_padding_width = 5;
    hide_window_decorations = true;
    background_opacity = "0.9";
    remember_window_size = false;
    cursor_shape = "block";
    copy_on_select = false;
  };
  keybindings = {
    "ctrl+backspace" = "send_text all \\x17";
    "ctrl+delete" = "send_text all \\x1bd";
    "ctrl+equal" = "change_font_size all +1.0";
    "ctrl+minus" = "change_font_size all -1.0";
    "ctrl+0" = "change_font_size all 0";
  };
  mouseBindings = {
    "ctrl+scroll_up" = "change_font_size all +1.0";
    "ctrl+scroll_down" = "change_font_size all -1.0";
  };
}
