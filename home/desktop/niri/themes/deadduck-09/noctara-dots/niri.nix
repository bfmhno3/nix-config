{
  lib,
  mkRule,
  noctaliaMsg,
  fileManager,
}:
let
  workspaces =
    modifier: action:
    lib.listToAttrs (
      map (number: lib.nameValuePair "${modifier}+${toString number}" { ${action} = number; }) (
        lib.range 1 9
      )
    );
  slow = action: {
    _props.cooldown-ms = 150;
    ${action} = { };
  };
  locked = action: action // { _props.allow-when-locked = true; };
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
  _children = [
    {
      blur = {
        passes = 2;
        offset = 3.0;
        noise = 0.03;
        saturation = 1.0;
      };
    }
  ]
  ++ map (mkRule "layer-rule") [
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
  ]
  ++ map (mkRule "window-rule") [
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
    {
      match = [ { app-id = "^dev\\.noctalia\\.Noctalia$"; } ];
      open-floating = true;
      default-column-width.fixed = 850;
      default-window-height.fixed = 700;
    }
  ];
  binds = {
    "Mod+Shift+Slash".show-hotkey-overlay = { };

    "Mod+L" = noctaliaMsg [
      "session"
      "lock"
    ];
    "Mod+Comma" = noctaliaMsg [
      "panel-toggle"
      "wallpaper"
    ];
    "Mod+Period" = noctaliaMsg [
      "panel-toggle"
      "launcher"
      "/emo "
    ];
    "Mod+V" = noctaliaMsg [
      "panel-toggle"
      "clipboard"
    ];
    "Mod+D" = noctaliaMsg [
      "panel-toggle"
      "control-center"
    ];
    "Mod+N" = noctaliaMsg [
      "panel-toggle"
      "control-center"
      "notifications"
    ];
    "Mod+Escape" = noctaliaMsg [
      "panel-toggle"
      "session"
    ];
    "Mod+Alt+I" = noctaliaMsg [ "settings-toggle" ];
    "Alt+Tab" = noctaliaMsg [ "window-switcher" ];
    "Alt+Space" = noctaliaMsg [
      "panel-toggle"
      "launcher"
    ];

    "Mod+T".spawn = "kitty";
    "Mod+B".spawn = "google-chrome-stable";
    "Mod+E".spawn = fileManager;
    "Mod+O".spawn = "obsidian";
    "Mod+C".spawn = "code";

    "Mod+Q" = {
      _props.repeat = false;
      close-window = { };
    };
    "Mod+Tab" = {
      _props.repeat = false;
      toggle-overview = { };
    };

    "Alt+H".focus-column-left = { };
    "Alt+J".focus-window-down = { };
    "Alt+K".focus-window-up = { };
    "Alt+L".focus-column-right = { };
    "Mod+Shift+Left".move-column-left = { };
    "Mod+Shift+Down".move-window-down = { };
    "Mod+Shift+Up".move-window-up = { };
    "Mod+Shift+Right".move-column-right = { };
    "Alt+Shift+H".move-column-left = { };
    "Alt+Shift+J".move-window-down = { };
    "Alt+Shift+K".move-window-up = { };
    "Alt+Shift+L".move-column-right = { };
    "Mod+Home".focus-column-first = { };
    "Mod+End".focus-column-last = { };
    "Mod+Ctrl+Home".move-column-to-first = { };
    "Mod+Ctrl+End".move-column-to-last = { };

    "Mod+Ctrl+Left".focus-monitor-left = { };
    "Mod+Ctrl+Down".focus-monitor-down = { };
    "Mod+Ctrl+Up".focus-monitor-up = { };
    "Mod+Ctrl+Right".focus-monitor-right = { };
    "Mod+Shift+Ctrl+Left".move-column-to-monitor-left = { };
    "Mod+Shift+Ctrl+Down".move-column-to-monitor-down = { };
    "Mod+Shift+Ctrl+Up".move-column-to-monitor-up = { };
    "Mod+Shift+Ctrl+Right".move-column-to-monitor-right = { };
    "Mod+Shift+Ctrl+H".move-column-to-monitor-left = { };
    "Mod+Shift+Ctrl+J".move-column-to-monitor-down = { };
    "Mod+Shift+Ctrl+K".move-column-to-monitor-up = { };
    "Mod+Shift+Ctrl+L".move-column-to-monitor-right = { };

    "Mod+Ctrl+V".toggle-window-floating = { };
    Print.screenshot = { };
    "Ctrl+Print".screenshot-screen = { };
    "Alt+Print".screenshot-window = { };

    "Mod+Page_Down".focus-workspace-down = { };
    "Mod+Page_Up".focus-workspace-up = { };
    "Mod+U".focus-workspace-down = { };
    "Mod+I".focus-workspace-up = { };
    "Mod+Ctrl+Page_Down".move-column-to-workspace-down = { };
    "Mod+Ctrl+Page_Up".move-column-to-workspace-up = { };
    "Mod+Ctrl+U".move-column-to-workspace-down = { };
    "Mod+Ctrl+I".move-column-to-workspace-up = { };
    "Mod+Shift+Page_Down".move-workspace-down = { };
    "Mod+Shift+Page_Up".move-workspace-up = { };
    "Mod+Shift+U".move-workspace-down = { };
    "Mod+Shift+I".move-workspace-up = { };

    "Mod+WheelScrollDown" = slow "focus-workspace-down";
    "Mod+WheelScrollUp" = slow "focus-workspace-up";
    "Mod+Ctrl+WheelScrollDown" = slow "move-column-to-workspace-down";
    "Mod+Ctrl+WheelScrollUp" = slow "move-column-to-workspace-up";
    "Mod+WheelScrollRight".focus-column-right = { };
    "Mod+WheelScrollLeft".focus-column-left = { };
    "Mod+Ctrl+WheelScrollRight".move-column-right = { };
    "Mod+Ctrl+WheelScrollLeft".move-column-left = { };
    "Mod+Shift+WheelScrollDown".focus-column-right = { };
    "Mod+Shift+WheelScrollUp".focus-column-left = { };
    "Mod+Ctrl+Shift+WheelScrollDown".move-column-right = { };
    "Mod+Ctrl+Shift+WheelScrollUp".move-column-left = { };

    "Mod+BracketLeft".consume-or-expel-window-left = { };
    "Mod+BracketRight".consume-or-expel-window-right = { };
    "Mod+Ctrl+Comma".consume-window-into-column = { };
    "Mod+Ctrl+Period".expel-window-from-column = { };
    "Mod+R".switch-preset-column-width = { };
    "Mod+Shift+R".switch-preset-column-width-back = { };
    "Mod+Ctrl+Shift+R".switch-preset-window-height = { };
    "Mod+Ctrl+R".reset-window-height = { };
    "Mod+F".maximize-column = { };
    "Mod+Shift+F".fullscreen-window = { };
    "Mod+Ctrl+F".expand-column-to-available-width = { };
    "Mod+Shift+C".center-column = { };
    "Mod+Ctrl+C".center-visible-columns = { };
    "Mod+Minus".set-column-width = "-10%";
    "Mod+Equal".set-column-width = "+10%";
    "Mod+Shift+Minus".set-window-height = "-10%";
    "Mod+Shift+Equal".set-window-height = "+10%";

    XF86AudioRaiseVolume = locked (noctaliaMsg [ "volume-up" ]);
    XF86AudioLowerVolume = locked (noctaliaMsg [ "volume-down" ]);
    XF86AudioMute = locked (noctaliaMsg [ "volume-mute" ]);
    XF86AudioMicMute = locked (noctaliaMsg [ "mic-mute" ]);
    XF86AudioPlay = locked (noctaliaMsg [
      "media"
      "toggle"
    ]);
    XF86AudioStop = locked (noctaliaMsg [
      "media"
      "stop"
    ]);
    XF86AudioPrev = locked (noctaliaMsg [
      "media"
      "previous"
    ]);
    XF86AudioNext = locked (noctaliaMsg [
      "media"
      "next"
    ]);
    XF86MonBrightnessUp = locked (noctaliaMsg [ "brightness-up" ]);
    XF86MonBrightnessDown = locked (noctaliaMsg [ "brightness-down" ]);
    "Ctrl+Alt+Delete".quit = { };
  }
  // workspaces "Mod" "focus-workspace"
  // workspaces "Mod+Shift" "move-column-to-workspace";
}
