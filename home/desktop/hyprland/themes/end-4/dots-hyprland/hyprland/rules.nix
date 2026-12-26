let
  title = regex: { match.title = regex; };
  class = regex: { match.class = regex; };
  layer = regex: { match.namespace = regex; };
  float.float = true;
  dialog = {
    center = true;
    float = true;
  };
  relative = width: height: {
    size = [
      "(monitor_w*${width})"
      "(monitor_h*${height})"
    ];
  };
  panel = relative "0.45" "0.45" // dialog;
  noAnim.no_anim = true;
  blurAbove = ignore_alpha: {
    blur = true;
    inherit ignore_alpha;
  };
  animation = animation: { inherit animation; };
in
{
  window_rule = [
    # XWayland context menus
    {
      match = {
        class = "^()$";
        title = "^()$";
      };
      no_blur = true;
    }
    (class ".*" // { no_blur = true; })

    (title "^(Open File)(.*)$" // dialog)
    (title "^(Select a File)(.*)$" // dialog)
    (title "^(Choose wallpaper)(.*)$" // dialog // relative "0.60" "0.65")
    (title "^(Open Folder)(.*)$" // dialog)
    # Gale
    (title "^(Select the mod file to import)(.*)$" // dialog)
    (title "^(Save As)(.*)$" // dialog)
    (title "^(Library)(.*)$" // dialog)
    (title "^(File Upload)(.*)$" // dialog)
    (title "^(.*)(wants to save)$" // dialog)
    (title "^(.*)(wants to open)$" // dialog)
    (class "^(blueberry\\.py)$" // float)
    (class "^(guifetch)$" // float)
    (class "^(pavucontrol)$" // panel)
    (class "^(org.pulseaudio.pavucontrol)$" // panel)
    (class "^(nm-connection-editor)$" // panel)
    (class ".*plasmawindowed.*" // float)
    (class "kcm_.*" // float)
    (class ".*bluedevilwizard" // float)
    (title ".*Welcome" // float)
    (title "^(illogical-impulse Settings)$" // float)
    (title ".*Shell conflicts.*" // float)
    (class "org.freedesktop.impl.portal.desktop.kde" // float // relative "0.60" "0.65")
    (class "^(Zotero)$" // float // relative "0.45" "0.45")

    # kde-material-you-colors spawns this window on every light/dark switch.
    (
      class "^(plasma-changeicons)$"
      // float
      // {
        no_initial_focus = true;
        move = [
          999999
          999999
        ];
      }
    )
    (
      title "^(Copying — Dolphin)$"
      // {
        move = [
          40
          80
        ];
      }
    )

    # Restored window states must not override tiling.
    (class ".*" // { suppress_event = "maximize"; })
    (class "^dev\\.warp\\.Warp$" // { tile = true; })

    (
      title "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$"
      // float
      // relative "0.25" "0.25"
      // {
        keep_aspect_ratio = true;
        move = [
          "(monitor_w*0.73)"
          "(monitor_h*0.72)"
        ];
        pin = true;
      }
    )
    (
      title ".*is sharing (a window|your screen).*"
      // float
      // {
        pin = true;
        move = [
          "(monitor_w*.5-window_w*.5)"
          "(monitor_h-window_h-12)"
        ];
      }
    )

    # Tearing
    (title ".*\\.exe" // { immediate = true; })
    (title ".*minecraft.*" // { immediate = true; })
    (class "^(steam_app).*" // { immediate = true; })

    {
      match.float = 0;
      no_shadow = true;
    }
  ];

  workspace_rule = [
    {
      workspace = "special:special";
      gaps_out = 30;
    }
  ];

  layer_rule = [
    (layer ".*" // { xray = true; })
  ]
  ++ map (regex: layer regex // noAnim) [
    "walker"
    "selection"
    "overview"
    "anyrun"
    "indicator.*"
    "osk"
    "hyprpicker"
    "noanim"
  ]
  ++ [
    (layer "gtk-layer-shell" // blurAbove 0)
    (layer "launcher" // blurAbove 0.5)
    (layer "notifications" // blurAbove 0.69)
    # wlogout
    (layer "logout_dialog" // { blur = true; })
    (layer "sideleft.*" // animation "slide left")
    (layer "sideright.*" // animation "slide right")
    (layer "session[0-9]*" // { blur = true; })
  ]
  ++ map (regex: layer regex // blurAbove 0.6) [
    "bar[0-9]*"
    "barcorner.*"
    "dock[0-9]*"
    "indicator.*"
    "overview[0-9]*"
    "cheatsheet[0-9]*"
    "sideright[0-9]*"
    "sideleft[0-9]*"
    "osk[0-9]*"
  ]
  ++ [
    (layer "quickshell:.*" // blurAbove 0.79 // { blur_popups = true; })
    (layer "quickshell:background" // { blur = false; })
    (layer "quickshell:bar" // animation "slide")
    (layer "quickshell:actionCenter" // noAnim)
    (layer "quickshell:cheatsheet" // animation "slide bottom")
    (layer "quickshell:dock" // animation "slide bottom")
    (layer "quickshell:screenCorners" // animation "popin 120%")
    (layer "quickshell:lockWindowPusher" // noAnim)
    (layer "quickshell:notificationPopup" // animation "fade")
    (layer "quickshell:overlay" // noAnim // { ignore_alpha = 1; })
    (layer "quickshell:overview" // noAnim)
    (layer "quickshell:osk" // animation "slide bottom")
    (layer "quickshell:polkit" // noAnim)
    # Tooltips pick up a wrong tint unless both are set.
    (
      layer "quickshell:popup"
      // {
        xray = false;
        ignore_alpha = 1;
      }
    )
    (layer "quickshell:mediaControls" // { ignore_alpha = 1; })
    (layer "quickshell:reloadPopup" // animation "slide")
    (layer "quickshell:regionSelector" // noAnim)
    (layer "quickshell:screenshot" // noAnim)
    (layer "quickshell:session" // blurAbove 0 // noAnim)
    (layer "quickshell:sidebarRight" // animation "slide right")
    (layer "quickshell:sidebarLeft" // animation "slide left")
    (layer "quickshell:verticalBar" // animation "slide")
    (layer "quickshell:osk" // { order = -1; })
    # Waffle panel family
    (layer "quickshell:wallpaperSelector" // animation "slide top")
    (layer "quickshell:wNotificationCenter" // noAnim)
    (layer "quickshell:wOnScreenDisplay" // noAnim)
    (layer "quickshell:wStartMenu" // noAnim)
    (layer "quickshell:wTaskView" // noAnim // { ignore_alpha = 0; })
    # Launchers
    (layer "gtk4-layer-shell" // noAnim)
  ];
}
