{ noctaliaMsg, ... }:
let
  locked = action: action // { _props.allow-when-locked = true; };
in
{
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
}
