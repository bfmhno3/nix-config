{
  opacity,
  unfocused,
  blur,
  xray,
}:
[
  {
    window-rule = {
      inherit opacity;
      background-effect = { inherit blur xray; };
    };
  }
  {
    window-rule = {
      match._props.is-focused = false;
      opacity = unfocused;
    };
  }
]
