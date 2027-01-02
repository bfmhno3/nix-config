let
  spring = stiffness: {
    spring._props = {
      damping-ratio = 1.0;
      inherit stiffness;
      epsilon = 0.0001;
    };
  };
in
{
  input = {
    keyboard.xkb = { };
    touchpad = {
      tap = { };
      natural-scroll = { };
      disabled-on-external-mouse = { };
    };
  };
  cursor = {
    xcursor-theme = "Bibata-Modern-Ice";
    xcursor-size = 22;
  };
  layout = {
    gaps = 28;
    center-focused-column = "never";
    focus-ring.width = 4;
    border.off = { };
    preset-column-widths._children = [
      { proportion = 0.33333; }
      { proportion = 0.5; }
      { proportion = 0.66667; }
      { proportion = 1.0; }
    ];
    default-column-width.proportion = 0.5;
  };
  animations = {
    workspace-switch = spring 1000;
    horizontal-view-movement = spring 1000;
    window-movement = spring 1000;
    window-resize = spring 1000;
    overview-open-close = spring 850;
    window-open = {
      duration-ms = 300;
      curve = "ease-out-cubic";
    };
    window-close = {
      duration-ms = 200;
      curve = "ease-out-quad";
    };
    screenshot-ui-open = {
      duration-ms = 200;
      curve = "ease-out-quad";
    };
  };
}
