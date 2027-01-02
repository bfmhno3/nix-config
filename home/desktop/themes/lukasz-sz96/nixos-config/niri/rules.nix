[
  {
    geometry-corner-radius = 18;
    clip-to-geometry = true;
    # Without this the ring fills the area behind translucent windows.
    draw-border-with-background = false;
    background-effect = {
      blur = true;
      xray = true;
      noise = 0.05;
      saturation = 2.4;
    };
  }
  {
    match = [
      { app-id = "^steam$"; }
      { app-id = "^com\\.heroicgameslauncher\\.hgl$"; }
      { app-id = "^net\\.lutris\\.Lutris$"; }
    ];
    variable-refresh-rate = true;
  }
  {
    match = [
      {
        title = "^(Open|Save|Save As|Open File|Choose File|Select File|File Upload|Preferences|Settings)$";
      }
    ];
    open-floating = true;
    default-column-width.proportion = 0.5;
    default-window-height.fixed = 720;
  }
]
