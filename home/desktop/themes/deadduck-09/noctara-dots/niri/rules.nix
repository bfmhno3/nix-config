[
  {
    geometry-corner-radius = 0;
    clip-to-geometry = true;
    draw-border-with-background = false;
    opacity = 0.975;
    background-effect = {
      blur = true;
      xray = false;
    };
  }
  {
    match = [ { title = "^(Picture-in-Picture|画中画)$"; } ];
    open-floating = true;
  }
  {
    match = [ { app-id = "^google-chrome$"; } ];
    background-effect = {
      blur = true;
      xray = true;
    };
  }
]
