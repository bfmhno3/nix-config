_: {
  font = {
    name = "JetBrainsMono Nerd Font";
    size = 11;
  };
  shellIntegration.mode = "no-cursor";
  settings = {
    background_opacity = "0.95";
    background_blur = 1;
    window_padding_width = "1 10";
    cursor_shape = "beam";
    cursor_blink_interval = 0;
    mouse_hide_wait = "2.0";
    url_style = "dotted";
    enable_audio_bell = false;
    modify_font = "cell_height 120%";
  };
  keybindings = import ../../end-4/dots-hyprland/kitty-keys.nix;
}
