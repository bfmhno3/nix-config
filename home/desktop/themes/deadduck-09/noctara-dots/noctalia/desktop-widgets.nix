let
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
  # The weather widget needs a position.
  location.auto_locate = true;
  weather = {
    enabled = true;
    unit = "metric";
  };
}
