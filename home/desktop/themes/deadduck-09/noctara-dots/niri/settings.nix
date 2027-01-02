let
  spring = {
    spring._props = {
      damping-ratio = 1.0;
      stiffness = 700;
      epsilon = 0.0001;
    };
  };
in
{
  input = {
    keyboard = {
      xkb = { };
      numlock = { };
    };
    touchpad = {
      tap = { };
      dwt = { };
      natural-scroll = { };
    };
    warp-mouse-to-focus = { };
    focus-follows-mouse = { };
  };
  cursor = {
    xcursor-theme = "Bibata-Modern-Classic";
    xcursor-size = 24;
  };
  layout = {
    gaps = 6;
    center-focused-column = "never";
    always-center-single-column = { };
    preset-column-widths._children = [
      { proportion = 0.5; }
      { proportion = 0.66667; }
      { proportion = 1.0; }
    ];
    default-column-width.proportion = 0.5;
    focus-ring.off = { };
    border.width = 2;
    shadow = {
      on = { };
      softness = 30;
      spread = 5;
      offset._props = {
        x = 0;
        y = 5;
      };
    };
  };
  animations = {
    workspace-switch.spring._props = {
      damping-ratio = 0.98;
      stiffness = 700;
      epsilon = 0.0001;
    };
    horizontal-view-movement = spring;
    window-movement = spring;
    window-resize = spring;
    overview-open-close = spring;
    window-open = {
      duration-ms = 200;
      curve = "ease-out-quad";
    };
    window-close = {
      duration-ms = 175;
      curve = "ease-out-quad";
    };
    screenshot-ui-open = {
      duration-ms = 210;
      curve = "ease-out-quad";
    };
  };
  # Alt+Tab opens Noctalia's window switcher instead.
  recent-windows.off = { };
}
