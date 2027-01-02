{
  noctaliaMsg,
  restartShell,
  ...
}:
let
  once = action: action // { _props.repeat = false; };
in
{
  "Mod+Alt+R" = once { spawn = restartShell; };
  "Mod+L" =
    noctaliaMsg [
      "session"
      "lock"
    ]
    // {
      _props.allow-when-locked = true;
    };
  "Mod+R" = noctaliaMsg [
    "panel-toggle"
    "launcher"
  ];
  "Mod+A" = once (noctaliaMsg [
    "panel-toggle"
    "launcher"
  ]);
  "Mod+MouseForward" = once (noctaliaMsg [
    "panel-toggle"
    "launcher"
  ]);
  "Mod+X" = noctaliaMsg [
    "panel-toggle"
    "session"
  ];
  "Mod+I" = once (noctaliaMsg [ "settings-toggle" ]);
  "Mod+V" = noctaliaMsg [
    "panel-toggle"
    "clipboard"
  ];
  "Mod+W" = once (noctaliaMsg [
    "panel-toggle"
    "wallpaper"
  ]);
  "Mod+Ctrl+W" = noctaliaMsg [ "wallpaper-random" ];
  XF86MonBrightnessUp = noctaliaMsg [ "brightness-up" ] // {
    _props.allow-when-locked = true;
  };
  XF86MonBrightnessDown = noctaliaMsg [ "brightness-down" ] // {
    _props.allow-when-locked = true;
  };
}
