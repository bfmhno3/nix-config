{
  overview = {
    backdrop-color = "#4c566a90";
    workspace-shadow.off = { };
  };
  environment = {
    XDG_CURRENT_DESKTOP = "niri";
    XDG_SESSION_TYPE = "wayland";
    GTK_IM_MODULE = "";
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_QPA_PLATFORMTHEME = "gtk3";
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
  };
  hotkey-overlay.skip-at-startup = { };
  prefer-no-csd = { };
  debug.honor-xdg-activation-with-invalid-serial = { };
  recent-windows = {
    binds = {
      "Alt+Tab".next-window._props.scope = "output";
      "Alt+Shift+Tab".previous-window._props.scope = "output";
      "Alt+grave".next-window._props.filter = "app-id";
      "Alt+Shift+grave".previous-window._props.filter = "app-id";
    };
    highlight = {
      corner-radius = 12;
      active-color = "#b6c7e7";
      urgent-color = "#ffb4ab";
    };
  };
  cursor = {
    xcursor-theme = "Adwaita";
    xcursor-size = 24;
  };
  animations = {
    workspace-switch.spring._props = {
      damping-ratio = 0.8;
      stiffness = 523;
      epsilon = 0.0001;
    };
    window-open = {
      duration-ms = 150;
      curve = "ease-out-expo";
    };
    window-close = {
      duration-ms = 150;
      curve = "ease-out-quad";
    };
    horizontal-view-movement.spring._props = {
      damping-ratio = 0.85;
      stiffness = 423;
      epsilon = 0.0001;
    };
    window-movement.spring._props = {
      damping-ratio = 0.75;
      stiffness = 323;
      epsilon = 0.0001;
    };
    window-resize.spring._props = {
      damping-ratio = 0.85;
      stiffness = 423;
      epsilon = 0.0001;
    };
    config-notification-open-close.spring._props = {
      damping-ratio = 0.65;
      stiffness = 923;
      epsilon = 0.001;
    };
    screenshot-ui-open = {
      duration-ms = 200;
      curve = "ease-out-quad";
    };
    overview-open-close.spring._props = {
      damping-ratio = 0.85;
      stiffness = 800;
      epsilon = 0.0001;
    };
  };
  gestures.hot-corners.off = { };
  input = {
    keyboard = {
      xkb = { };
      numlock = { };
    };
    touchpad = {
      tap = { };
      natural-scroll = { };
      dwt = { };
      dwtp = { };
    };
    mouse.accel-speed = (-0.72);
    trackpoint = { };
  };
  layout = {
    background-color = "transparent";
    center-focused-column = "never";
    always-center-single-column = { };
    preset-column-widths._children = [
      { proportion = 0.33333; }
      { proportion = 0.5; }
      { proportion = 0.66667; }
    ];
    default-column-width.proportion = 0.5;
    tab-indicator = {
      active-color = "#b6c7e7";
      inactive-color = "#374761";
      urgent-color = "#ffb4ab";
    };
    insert-hint.color = "#b6c7e780";
  };
}
