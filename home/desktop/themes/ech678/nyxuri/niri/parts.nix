let
  azureGlow = {
    focus-ring = {
      width = 2;
      active-color = "#1a73e8";
      inactive-color = "transparent";
      urgent-color = "#ffb4ab";
    };
    shadow = {
      on = { };
      softness = 28;
      spread = 6;
      offset._props = {
        x = 0;
        y = 0;
      };
      draw-behind-window = false;
      color = "#1a73e895";
      inactive-color = "#00000045";
    };
  };
in
{
  layouts = {
    expressive = {
      radius = 16;
      gaps = 16;
    };
    compact = {
      radius = 12;
      gaps = 12;
    };
  };
  glows = {
    default = {
      focus-ring = {
        off = { };
        width = 0;
        active-color = "#b6c7e7";
        inactive-color = "#131315";
        urgent-color = "#ffb4ab";
      };
      shadow = {
        on = { };
        softness = 10;
        spread = 4;
        offset._props = {
          x = 0;
          y = 0;
        };
        color = "#00000070";
      };
    };
    glow = azureGlow;
    # Azure until Noctalia renders colors.kdl.
    glow-material-you = azureGlow;
  };
}
