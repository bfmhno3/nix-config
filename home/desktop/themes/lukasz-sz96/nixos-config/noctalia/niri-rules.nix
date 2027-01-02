{
  layout = { };
  layerRules = [
    {
      match = [ { namespace = "^noctalia-backdrop"; } ];
      place-within-backdrop = true;
    }
    {
      match = [ { namespace = "^noctalia-(bar-.+|notification|dock|panel)$"; } ];
      background-effect = {
        blur = true;
        xray = false;
        noise = 0.05;
        saturation = 2.6;
      };
    }
  ];
  windowRules = [ ];
}
