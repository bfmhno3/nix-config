{
  # Nyxuri moves its wallpaper into the backdrop, which a solid background would hide.
  layout.background-color = "transparent";
  layerRules = [
    {
      match = [ { namespace = "^noctalia-wallpaper*"; } ];
      place-within-backdrop = true;
    }
    {
      match = [ { namespace = "^noctalia-bar-bar$"; } ];
      opacity = 1.0;
      geometry-corner-radius = 0;
      shadow.off = { };
      background-effect.blur = false;
    }
  ];
  windowRules = [
    {
      match = [ { app-id = "^dev\\.noctalia\\.Noctalia$"; } ];
      open-floating = true;
      default-column-width.proportion = 0.65;
      default-window-height.proportion = 0.75;
    }
  ];
}
