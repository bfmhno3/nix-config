{
  lib,
  apps,
  scripts,
}:
let
  inherit (lib.generators) mkLuaInline toLua;
  lua = toLua { multiline = false; };
  call = name: args: mkLuaInline "hl.dsp.${name}(${lib.concatMapStringsSep ", " lua args})";
  exec = command: call "exec_cmd" [ command ];
  shell = name: call "global" [ "quickshell:${name}" ];
  focus = args: call "focus" [ args ];
  move = args: call "window.move" [ args ];
  inGroup =
    dispatcher: extra: i:
    mkLuaInline "function() hl.dispatch(hl.dsp.${dispatcher}({ workspace = workspace_in_group(${toString i})${extra} })) end";
  zoom = value: mkLuaInline "function() zoom(${toString value}) end";
  bind = keys: action: {
    _args = [
      keys
      action
    ];
  };
  bindWith = options: keys: action: {
    _args = [
      keys
      action
      options
    ];
  };
  described = description: bindWith { inherit description; };
  range = lib.range 1 10;
  # evdev keycodes: layouts such as AZERTY put other symbols on the number row.
  numberKeys = [
    10
    11
    12
    13
    14
    15
    16
    17
    18
    19
  ];
  keypadKeys = [
    87
    88
    89
    83
    84
    85
    79
    80
    81
    90
  ];
  digit = i: toString (lib.mod i 10);

  ipc = "qs -c ii ipc call";
  unlessShell = command: exec "${ipc} TEST_ALIVE || ${command}";
  screenshot = "grim -o \"$(hyprctl activeworkspace -j | jq -r '.monitor')\"";
  mediaNext = "playerctl next || playerctl position `bc <<< \"100 * $(playerctl metadata mpris:length) / 1000000 / 100\"`";
  searchToggle = exec "${ipc} search toggle || pkill fuzzel || fuzzel";
  arrows = [
    {
      key = "Left";
      direction = "l";
    }
    {
      key = "Right";
      direction = "r";
    }
    {
      key = "Up";
      direction = "u";
    }
    {
      key = "Down";
      direction = "d";
    }
  ];
  goTo = inGroup "focus" "";
  sendTo = inGroup "window.move" ", follow = false";
  toggleSpecial = call "workspace.toggle_special" [ "special" ];
  locked = {
    locked = true;
  };
  repeating = {
    locked = true;
    repeating = true;
  };
in
[
  (bindWith {
    release = true;
    description = "Shell: Toggle search";
  } "SUPER + SUPER_L" searchToggle)
  (bindWith { release = true; } "SUPER + SUPER_R" searchToggle)
]
++
  lib.concatMap
    (
      options:
      map
        (
          key:
          bindWith (
            {
              ignore_mods = true;
              transparent = true;
            }
            // options
          ) key (shell "workspaceNumber")
        )
        [
          "SUPER_L"
          "SUPER_R"
        ]
    )
    [
      { }
      { release = true; }
    ]
++ [
  (described "Shell: Toggle overview" "SUPER + Tab" (shell "overviewWorkspacesToggle"))
  (bind "SUPER + V" (shell "overviewClipboardToggle"))
  (bind "SUPER + Period" (shell "overviewEmojiToggle"))
  (described "Shell: Toggle left sidebar" "SUPER + A" (shell "sidebarLeftToggle"))
  (bind "SUPER + ALT + A" (shell "sidebarLeftToggleDetach"))
  (bind "SUPER + B" (shell "sidebarLeftToggle"))
  (bind "SUPER + O" (shell "sidebarLeftToggle"))
  (described "Shell: Toggle right sidebar" "SUPER + N" (shell "sidebarRightToggle"))
  (described "Shell: Toggle cheatsheet" "SUPER + Slash" (shell "cheatsheetToggle"))
  (described "Shell: Toggle on-screen keyboard" "SUPER + K" (shell "oskToggle"))
  (described "Shell: Toggle media controls" "SUPER + M" (shell "mediaControlsToggle"))
  (described "Shell: Toggle widget overlay" "SUPER + G" (shell "overlayToggle"))
  (described "Shell: Toggle session menu" "CTRL + ALT + Delete" (shell "sessionToggle"))
  (described "Shell: Toggle bar" "SUPER + J" (shell "barToggle"))
  (bind "CTRL + ALT + Delete" (unlessShell "pkill wlogout || wlogout -p layer-shell"))
  (bind "SHIFT + SUPER + ALT + Slash" (exec "qs -p ${dirOf scripts}/welcome.qml"))

  (bindWith repeating "XF86MonBrightnessUp" (
    exec "${ipc} brightness increment || brightnessctl s 5%+"
  ))
  (bindWith repeating "XF86MonBrightnessDown" (
    exec "${ipc} brightness decrement || brightnessctl s 5%-"
  ))
  (bindWith repeating "XF86AudioRaiseVolume" (
    exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%+ -l 1.5"
  ))
  (bindWith repeating "XF86AudioLowerVolume" (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"))

  (described "Shell: Change wallpaper" "CTRL + SUPER + T" (shell "wallpaperSelectorToggle"))
  (described "Shell: Random wallpaper" "CTRL + SUPER + ALT + T" (shell "wallpaperSelectorRandom"))
  (described "Shell: Toggle light/dark mode" "CTRL + SUPER + SHIFT + D" (shell "toggleLightDark"))
  (bind "CTRL + SUPER + T" (unlessShell "${scripts}/colors/switchwall.sh"))
  # nixpkgs wraps the binary, so killall cannot match its process name.
  (described "Shell: Restart widgets" "CTRL + SUPER + R" (
    exec "killall ydotool; qs -c ii kill; qs -c ii &"
  ))
  (described "Shell: Cycle panel family" "CTRL + SUPER + P" (shell "panelFamilyCycle"))

  (described "Utilities: Clipboard history >> clipboard" "SUPER + V" (
    unlessShell "pkill fuzzel || cliphist list | fuzzel --match-mode fzf --dmenu | cliphist decode | wl-copy"
  ))
  (described "Utilities: Emoji >> clipboard" "SUPER + Period" (
    unlessShell "pkill fuzzel || ${scripts}/hyprland/fuzzel-emoji.sh copy"
  ))
  (described "Utilities: Screen snip" "SUPER + SHIFT + S" (shell "regionScreenshot"))
  (bind "SUPER + SHIFT + S" (
    unlessShell "pidof slurp || hyprshot --freeze --clipboard-only --mode region --silent"
  ))
  (described "Utilities: Google Lens" "SUPER + SHIFT + A" (shell "regionSearch"))
  (bind "SUPER + SHIFT + A" (unlessShell "pidof slurp || ${scripts}/hyprland/snip_to_search.sh"))
  (described "Utilities: Character recognition >> clipboard" "SUPER + SHIFT + X" (shell "regionOcr"))
  (described "Utilities: Translate screen content" "SUPER + SHIFT + T" (shell "screenTranslate"))
  (bind "SUPER + SHIFT + X" (
    unlessShell ''pidof slurp || grim -g "$(slurp $SLURP_ARGS)" "/tmp/ocr_image.png" && tesseract "/tmp/ocr_image.png" stdout -l $(tesseract --list-langs | awk 'NR>1{print $1}' | tr '\\n' '+' | sed 's/\\+$/\\n/') | wl-copy && rm "/tmp/ocr_image.png"''
  ))
  (described "Utilities: Pick color #RRGGBB >> clipboard" "SUPER + SHIFT + C" (exec "hyprpicker -a"))
  (bindWith {
    locked = true;
    description = "Utilities: Record region (no sound)";
  } "SUPER + SHIFT + R" (shell "regionRecord"))
  (bindWith locked "SUPER + SHIFT + R" (unlessShell "${scripts}/videos/record.sh"))
  (bindWith locked "SUPER + ALT + R" (shell "regionRecord"))
  (bindWith locked "SUPER + ALT + R" (unlessShell "${scripts}/videos/record.sh"))
  (bindWith locked "CTRL + ALT + R" (exec "${scripts}/videos/record.sh --fullscreen"))
  (bindWith {
    locked = true;
    description = "Utilities: Record screen (with sound)";
  } "SUPER + SHIFT + ALT + R" (exec "${scripts}/videos/record.sh --fullscreen --sound"))
  (bindWith {
    locked = true;
    description = "Utilities: Screenshot >> clipboard";
  } "Print" (exec "${screenshot} - | wl-copy"))
  (bindWith
    {
      locked = true;
      non_consuming = true;
      description = "Utilities: Screenshot >> clipboard & file";
    }
    "CTRL + Print"
    (
      exec "mkdir -p $(xdg-user-dir PICTURES)/Screenshots && ${screenshot} $(xdg-user-dir PICTURES)/Screenshots/Screenshot_\"$(date '+%Y-%m-%d_%H.%M.%S')\".png"
    )
  )
  (bindWith {
    locked = true;
    non_consuming = true;
  } "CTRL + Print" (exec "${screenshot} - | wl-copy"))
  (described "Utilities: Generate AI summary for selected text" "SUPER + SHIFT + ALT + mouse:273" (
    exec "${scripts}/hyprland/ai/primary-buffer-query.sh"
  ))

  (bindWith {
    repeating = true;
    description = "Screen: Zoom out";
  } "SUPER + Minus" (zoom "-0.3"))
  (bindWith {
    repeating = true;
    description = "Screen: Zoom in";
  } "SUPER + Equal" (zoom "0.3"))
  (bindWith { repeating = true; } "SUPER + code:82" (zoom "-0.3"))
  (bindWith { repeating = true; } "SUPER + code:86" (zoom "0.3"))

  (bindWith {
    locked = true;
    description = "Media: Next track";
  } "SUPER + SHIFT + N" (exec mediaNext))
  (bindWith locked "XF86AudioNext" (exec mediaNext))
  (bindWith locked "XF86AudioPrev" (exec "playerctl previous"))
  (bind "SUPER + SHIFT + ALT + mouse:275" (exec "playerctl previous"))
  (bind "SUPER + SHIFT + ALT + mouse:276" (exec mediaNext))
  (bindWith {
    locked = true;
    description = "Media: Previous track";
  } "SUPER + SHIFT + B" (exec "playerctl previous"))
  (bindWith {
    locked = true;
    description = "Media: Play/pause media";
  } "SUPER + SHIFT + P" (exec "playerctl play-pause"))
  (bindWith locked "XF86AudioPlay" (exec "playerctl play-pause"))
  (bindWith locked "XF86AudioPause" (exec "playerctl play-pause"))
  (bindWith locked "XF86AudioMute" (exec "wpctl set-mute @DEFAULT_SINK@ toggle"))
  (bindWith {
    locked = true;
    description = "Media: Toggle mute";
  } "SUPER + SHIFT + M" (exec "wpctl set-mute @DEFAULT_SINK@ toggle"))
  (bindWith locked "ALT + XF86AudioMute" (exec "wpctl set-mute @DEFAULT_SOURCE@ toggle"))
  (bindWith locked "XF86AudioMicMute" (exec "wpctl set-mute @DEFAULT_SOURCE@ toggle"))
  (bindWith {
    locked = true;
    description = "Media: Toggle mic";
  } "SUPER + ALT + M" (exec "wpctl set-mute @DEFAULT_SOURCE@ toggle"))

  (bindWith {
    mouse = true;
    description = "Window: Move";
  } "SUPER + mouse:272" (call "window.drag" [ ]))
  (bindWith { mouse = true; } "SUPER + mouse:274" (call "window.drag" [ ]))
  (bindWith {
    mouse = true;
    description = "Window: Resize";
  } "SUPER + mouse:273" (call "window.resize" [ ]))
]
++ map (
  { key, direction }:
  described "Window: Focus ${key}" "SUPER + ${key}" (focus {
    inherit direction;
  })
) arrows
++ [
  (bind "SUPER + BracketLeft" (focus {
    direction = "l";
  }))
  (bind "SUPER + BracketRight" (focus {
    direction = "r";
  }))
]
++ map (
  { key, direction }:
  described "Window: Move ${key}" "SUPER + SHIFT + ${key}" (move {
    inherit direction;
  })
) arrows
++ [
  (bindWith { non_consuming = true; } "ALT + F4" (
    exec "notify-send \"Wrong close keybind\" \"Super+Q to close. Use Alt+F4 for Windows VMs\" -a Hyprland"
  ))
  (described "Window: Close" "SUPER + Q" (call "window.close" [ ]))
  (described "Window: Forcefully zap a window" "SUPER + SHIFT + ALT + Q" (exec "hyprctl kill"))
  (bindWith { repeating = true; } "SUPER + Semicolon" (call "layout" [ "splitratio -0.1" ]))
  (bindWith { repeating = true; } "SUPER + Apostrophe" (call "layout" [ "splitratio +0.1" ]))
  (described "Window: Float/Tile" "SUPER + ALT + Space" (
    call "window.float" [ { action = "toggle"; } ]
  ))
  (described "Window: Maximize" "SUPER + D" (
    call "window.fullscreen" [
      {
        mode = "maximized";
        action = "toggle";
      }
    ]
  ))
  (described "Window: Fullscreen" "SUPER + F" (
    call "window.fullscreen" [
      {
        mode = "fullscreen";
        action = "toggle";
      }
    ]
  ))
  (described "Window: Fullscreen spoof" "SUPER + ALT + F" (
    call "window.fullscreen_state" [
      {
        internal = 0;
        client = 3;
        action = "toggle";
      }
    ]
  ))
  (described "Window: Pin" "SUPER + P" (call "window.pin" [ ]))
]
++ map (
  i: described "Window: Send to workspace ${toString i}" "SUPER + ALT + ${digit i}" (sendTo i)
) range
++ lib.imap1 (i: code: bind "SUPER + ALT + code:${toString code}" (sendTo i)) keypadKeys
++ [
  (bind "SUPER + SHIFT + mouse_up" (move {
    workspace = "r-1";
  }))
  (bind "SUPER + SHIFT + mouse_down" (move {
    workspace = "r+1";
  }))
  (bind "SUPER + ALT + mouse_up" (move {
    workspace = "r-1";
  }))
  (bind "SUPER + ALT + mouse_down" (move {
    workspace = "r+1";
  }))
  (described "Window: Send to workspace left" "SUPER + SHIFT + Page_Up" (move {
    workspace = "r-1";
  }))
  (described "Window: Send to workspace right" "SUPER + SHIFT + Page_Down" (move {
    workspace = "r+1";
  }))
  (bind "SUPER + ALT + Page_down" (move {
    workspace = "r+1";
  }))
  (bind "SUPER + ALT + Page_up" (move {
    workspace = "r-1";
  }))
  (bind "CTRL + SUPER + SHIFT + Right" (move {
    workspace = "r+1";
  }))
  (bind "CTRL + SUPER + SHIFT + Left" (move {
    workspace = "r-1";
  }))
  (described "Window: Send to scratchpad" "SUPER + ALT + S" (move {
    workspace = "special:special";
    follow = false;
  }))
  (bind "CTRL + SUPER + S" toggleSpecial)
]
++ map (i: described "Workspace: Focus ${toString i}" "SUPER + ${digit i}" (goTo i)) range
++ lib.imap1 (i: code: bind "SUPER + code:${toString code}" (goTo i)) numberKeys
++ lib.imap1 (i: code: bind "SUPER + code:${toString code}" (goTo i)) keypadKeys
++ [
  (described "Workspace: Focus left" "CTRL + SUPER + Left" (focus {
    workspace = "r-1";
  }))
  (described "Workspace: Focus right" "CTRL + SUPER + Right" (focus {
    workspace = "r+1";
  }))
  (bind "CTRL + SUPER + ALT + Left" (focus {
    workspace = "m-1";
  }))
  (bind "CTRL + SUPER + ALT + Right" (focus {
    workspace = "m+1";
  }))
  (bind "SUPER + Page_Down" (focus {
    workspace = "r+1";
  }))
  (bind "SUPER + Page_Up" (focus {
    workspace = "r-1";
  }))
  (bind "CTRL + SUPER + Page_Down" (focus {
    workspace = "r+1";
  }))
  (bind "CTRL + SUPER + Page_Up" (focus {
    workspace = "r-1";
  }))
  (bind "SUPER + mouse_down" (focus {
    workspace = "+1";
  }))
  (bind "SUPER + mouse_up" (focus {
    workspace = "-1";
  }))
  (bind "CTRL + SUPER + mouse_down" (focus {
    workspace = "r+1";
  }))
  (bind "CTRL + SUPER + mouse_up" (focus {
    workspace = "r-1";
  }))
  (described "Workspace: Toggle scratchpad" "SUPER + S" toggleSpecial)
  (bind "SUPER + mouse:275" toggleSpecial)
  (bind "CTRL + SUPER + BracketLeft" (focus {
    workspace = "-1";
  }))
  (bind "CTRL + SUPER + BracketRight" (focus {
    workspace = "+1";
  }))
  (bind "CTRL + SUPER + Up" (focus {
    workspace = "r-5";
  }))
  (bind "CTRL + SUPER + Down" (focus {
    workspace = "r+5";
  }))

  (bind "SUPER + ALT + F11" (
    exec "bash -c 'RANDOM_IMAGE=$(find ~/Pictures -type f | shuf -n 1); ACTION=$(notify-send \"Test notification with body image\" \"This notification should contain your user account <b>image</b> and <a href=\\\"https://discord.com/app\\\">Discord</a> <b>icon</b>. Oh and here is a random image in your Pictures folder: <img src=\\\"$RANDOM_IMAGE\\\" alt=\\\"Testing image\\\"/>\" -a \"Hyprland\" -p -h \"string:image-path:/var/lib/AccountsService/icons/$USER\" -t 6000 -i \"discord\" -A \"openImage=Profile image\" -A \"action2=Open the random image\" -A \"action3=Useless button\"); [[ $ACTION == *openImage ]] && xdg-open \"/var/lib/AccountsService/icons/$USER\"; [[ $ACTION == *action2 ]] && xdg-open \"$RANDOM_IMAGE\"'"
  ))
  (bind "SUPER + ALT + F12" (
    exec "bash -c 'RANDOM_IMAGE=$(find ~/Pictures -type f | shuf -n 1); ACTION=$(notify-send \"Test notification\" \"This notification should contain a random image in your <b>Pictures</b> folder and <a href=\\\"https://discord.com/app\\\">Discord</a> <b>icon</b>.\n<i>Flick right to dismiss!</i>\" -a \"Discord (fake)\" -p -h \"string:image-path:$RANDOM_IMAGE\" -t 6000 -i \"discord\" -A \"openImage=Profile image\" -A \"action2=Useless button\"); [[ $ACTION == *openImage ]] && xdg-open \"/var/lib/AccountsService/icons/$USER\"'"
  ))
  (bind "SUPER + ALT + Equal" (
    exec "notify-send 'Urgent notification' 'Ah hell no' -u critical -a 'Hyprland keybind'"
  ))

  (described "Session: Lock" "SUPER + L" (exec "loginctl lock-session"))
  (bindWith {
    locked = true;
    description = "Session: Sleep";
  } "SUPER + SHIFT + L" (exec "systemctl suspend || loginctl suspend"))
  (described "Session: Shut down" "CTRL + SHIFT + ALT + SUPER + Delete" (
    exec "systemctl poweroff || loginctl poweroff"
  ))

  (described "App: Terminal" "SUPER + Return" (exec apps.terminal))
  (bind "SUPER + T" (exec apps.terminal))
  (bind "CTRL + ALT + T" (exec apps.terminal))
  (described "App: File manager" "SUPER + E" (exec apps.fileManager))
  (described "App: Browser" "SUPER + W" (exec apps.browser))
  (described "App: Code editor" "SUPER + C" (exec apps.codeEditor))
  (described "App: Office software" "CTRL + SUPER + SHIFT + ALT + W" (exec apps.officeSoftware))
  (described "App: Text editor" "SUPER + X" (exec apps.textEditor))
  (described "App: Volume mixer" "CTRL + SUPER + V" (exec apps.volumeMixer))
  (described "App: Settings app" "SUPER + I" (exec apps.settings))
  (described "App: Task manager" "CTRL + SHIFT + Escape" (exec apps.taskManager))
  (bind "CTRL + SUPER + Backslash" (
    mkLuaInline "hl.dsp.window.resize({ x = 640, y = 480, \"exact\" })"
  ))
]
