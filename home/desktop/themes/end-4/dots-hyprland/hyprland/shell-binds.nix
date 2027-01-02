{
  lib,
  scripts,
}:
let
  inherit (lib.generators) mkLuaInline;
  inherit (import ./lib.nix { inherit lib; })
    call
    exec
    bind
    bindWith
    described
    locked
    ;
  shell = name: call "global" [ "quickshell:${name}" ];
  repeating = {
    locked = true;
    repeating = true;
  };
  ipc = "qs -c ii ipc call";
  unlessShell = command: exec "${ipc} TEST_ALIVE || ${command}";
  screenshot = "grim -o \"$(hyprctl activeworkspace -j | jq -r '.monitor')\"";
  searchToggle = exec "${ipc} search toggle || pkill fuzzel || fuzzel";
  toggleOverview = mkLuaInline "function() hl.dispatch(hl.dsp.global(\"quickshell:overviewWorkspacesToggle\")) end";
in
{
  gesture =
    map
      (direction: {
        fingers = 4;
        inherit direction;
        action = toggleOverview;
      })
      [
        "up"
        "down"
      ];
  bind = [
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
  ];
}
