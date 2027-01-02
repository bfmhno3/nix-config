let
  title = regex: { match.title = regex; };
  layer = regex: { match.namespace = regex; };
  float.float = true;
  noAnim.no_anim = true;
  blurAbove = ignore_alpha: {
    blur = true;
    inherit ignore_alpha;
  };
  animation = animation: { inherit animation; };
in
{
  window_rule = [
    (title ".*Welcome" // float)
    (title "^(illogical-impulse Settings)$" // float)
    (title ".*Shell conflicts.*" // float)
  ];

  layer_rule = [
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
  ];
}
