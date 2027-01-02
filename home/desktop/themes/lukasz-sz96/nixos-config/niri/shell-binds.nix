{ noctaliaMsg, ... }:
let
  locked = action: action // { _props.allow-when-locked = true; };
in
{
  "Mod+Space" = noctaliaMsg [
    "panel-toggle"
    "launcher"
  ];
  "Mod+S" = noctaliaMsg [
    "panel-toggle"
    "control-center"
  ];
  "Mod+Comma" = noctaliaMsg [ "settings-toggle" ];
  "Mod+Shift+W" = noctaliaMsg [
    "panel-toggle"
    "wallpaper"
  ];
  "Mod+Ctrl+V" = noctaliaMsg [
    "panel-toggle"
    "clipboard"
  ];
  "Mod+N" = noctaliaMsg [ "notification-clear-active" ];
  "Mod+Shift+N" = noctaliaMsg [ "notification-dnd-toggle" ];
  "Mod+Ctrl+Shift+Space" = noctaliaMsg [ "theme-mode-toggle" ];
  "Mod+Alt+L" = noctaliaMsg [
    "session"
    "lock"
  ];
  "Mod+Shift+S" = noctaliaMsg [ "screenshot-region" ];
  "Mod+Ctrl+Shift+S" = noctaliaMsg [ "screenshot-fullscreen" ];

  XF86AudioRaiseVolume = locked (noctaliaMsg [ "volume-up" ]);
  XF86AudioLowerVolume = locked (noctaliaMsg [ "volume-down" ]);
  XF86AudioMute = locked (noctaliaMsg [ "volume-mute" ]);
  XF86MonBrightnessUp = locked (noctaliaMsg [ "brightness-up" ]);
  XF86MonBrightnessDown = locked (noctaliaMsg [ "brightness-down" ]);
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
}
