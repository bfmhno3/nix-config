{
  layout = { };
  layerRules = [
    {
      match = [ { namespace = "^noctalia-backdrop"; } ];
      place-within-backdrop = true;
    }
    {
      match = [ { namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd)$"; } ];
      background-effect = {
        xray = false;
        blur = false;
      };
    }
    {
      match = [ { namespace = "noctalia-window-switcher"; } ];
      background-effect = {
        blur = true;
        xray = false;
      };
    }
  ];
  windowRules = [
    {
      match = [ { app-id = "^dev\\.noctalia\\.Noctalia$"; } ];
      open-floating = true;
      default-column-width.fixed = 850;
      default-window-height.fixed = 700;
    }
  ];
}
