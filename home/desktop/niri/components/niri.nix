{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.niri.components.niri;
  noctalia = config.myHome.desktop.niri.components.noctalia;
  monitorConfig = config.myHome.desktop.niri.monitorConfig;
  luciole = config.myHome.apps.luciole.enable;
  themes = import ../themes/names.nix;
  enabled = cfg.enable && cfg.theme != null;
  isNyxuri = cfg.theme == themes.nyxuri;
  fileManager = if luciole then "luciole" else "nautilus";
  assets = ../themes/ech678/nyxuri/niri;
  configDir = "${config.xdg.configHome}/niri";
  eyecareFile = "${config.xdg.stateHome}/nyxuri/eyecare.kdl";
  toKDL = lib.hm.generators.toKDL { };

  layouts = {
    expressive = {
      radius = 16;
      gaps = 16;
    };
    compact = {
      radius = 12;
      gaps = 12;
    };
  };
  azureGlow = {
    focus-ring = {
      width = 2;
      active-color = "#1a73e8";
      inactive-color = "transparent";
      urgent-color = "#ffb4ab";
    };
    shadow = {
      on = { };
      softness = 28;
      spread = 6;
      offset._props = {
        x = 0;
        y = 0;
      };
      draw-behind-window = false;
      color = "#1a73e895";
      inactive-color = "#00000045";
    };
  };
  glows = {
    default = {
      focus-ring = {
        off = { };
        width = 0;
        active-color = "#b6c7e7";
        inactive-color = "#131315";
        urgent-color = "#ffb4ab";
      };
      shadow = {
        on = { };
        softness = 10;
        spread = 4;
        offset._props = {
          x = 0;
          y = 0;
        };
        color = "#00000070";
      };
    };
    glow = azureGlow;
    # Azure until Noctalia renders colors.kdl.
    glow-material-you = azureGlow;
  };

  mkRule =
    kind: rule:
    let
      matchers = name: map (props: { ${name}._props = props; }) (rule.${name} or [ ]);
    in
    {
      ${kind} =
        removeAttrs rule [
          "match"
          "exclude"
        ]
        // {
          _children = matchers "match" ++ matchers "exclude";
        };
    };
  effectRules =
    {
      opacity,
      unfocused,
      blur,
      xray,
    }:
    [
      {
        window-rule = {
          inherit opacity;
          background-effect = { inherit blur xray; };
        };
      }
      {
        window-rule = {
          match._props.is-focused = false;
          opacity = unfocused;
        };
      }
    ];
  eyecareEffects = pkgs.writeText "eyecare.kdl" (toKDL {
    _children = effectRules {
      opacity = 1.0;
      unfocused = 1.0;
      blur = false;
      xray = false;
    };
    blur.off = { };
  });
  rules = import (assets + "/rules.nix");

  script =
    name: runtimeInputs: text:
    lib.getExe (pkgs.writeShellApplication { inherit name runtimeInputs text; });
  eyecareToggle = script "nyxuri-eyecare" [ pkgs.systemd pkgs.libnotify ] ''
    if systemctl --user is-active --quiet nyxuri-eyecare.service; then
      systemctl --user stop nyxuri-eyecare.service
      notify-send -t 2000 'Eye Care : Off'
    else
      systemctl --user start nyxuri-eyecare.service
      notify-send -t 2000 'Eye Care : On'
    fi
  '';
  # Noctalia holds the gamma control while its night light runs, so release it first and restore it afterwards.
  eyecareStart = script "nyxuri-eyecare-start" [ pkgs.coreutils pkgs.noctalia pkgs.niri ] ''
    noctalia msg config-get nightlight.enabled > "$RUNTIME_DIRECTORY/nightlight" || true
    noctalia msg nightlight-disable || true
    mkdir -p ${lib.escapeShellArg (dirOf eyecareFile)}
    ln -sfn ${eyecareEffects} ${lib.escapeShellArg eyecareFile}
    niri msg action load-config-file || true
  '';
  eyecareStop = script "nyxuri-eyecare-stop" [ pkgs.coreutils pkgs.noctalia pkgs.niri ] ''
    rm -f ${lib.escapeShellArg eyecareFile}
    niri msg action load-config-file || true
    if [[ "$(cat "$RUNTIME_DIRECTORY/nightlight")" == true ]]; then
      noctalia msg nightlight-enable || true
    fi
  '';
  scratchpad =
    script "nyxuri-scratchpad"
      [
        pkgs.jq
        pkgs.kitty
        pkgs.niri
        pkgs.tmux
        pkgs.util-linux
      ]
      ''
        exec 9>"$XDG_RUNTIME_DIR/nyxuri-scratchpad.lock"
        flock -n 9 || exit 0

        workspace="$(niri msg -j workspaces | jq -r '.[] | select(.is_focused) | .id')"
        window="$(niri msg -j windows | jq -r 'first(.[] | select(.app_id == "scratchpad") | "\(.id) \(.workspace_id)")')"
        if [[ -n $window ]]; then
          niri msg action close-window --id "''${window% *}"
          [[ ''${window#* } != "$workspace" ]] || exit 0
        fi
        niri msg action spawn -- kitty --app-id scratchpad --title Scratchpad \
          tmux new-session -A -D -s scratch \
          "fish -C 'function fish_greeting; end' -C 'set -g fish_history scratchpad'" \
          \; set-option status off \
          \; set-option mouse on \
          \; set-option history-limit 50000
      '';
  # nixpkgs wraps the binary, and the kernel truncates its process name to 15 characters.
  restartShell = script "nyxuri-restart-shell" [ pkgs.procps pkgs.coreutils ] ''
    pkill -x '\.?noctalia(-wrapp)?' || true
    while pgrep -x '\.?noctalia(-wrapp)?' >/dev/null; do
      sleep 0.1
    done
    exec noctalia
  '';

  noctaliaMsg = args: {
    spawn = [
      "noctalia"
      "msg"
    ]
    ++ args;
  };
  once = action: action // { _props.repeat = false; };
  shellBinds = {
    "Mod+Alt+R" = once { spawn = restartShell; };
    "Mod+L" =
      noctaliaMsg [
        "session"
        "lock"
      ]
      // {
        _props.allow-when-locked = true;
      };
    "Mod+E".spawn = fileManager;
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
    "Mod+N".spawn = eyecareToggle;
    "Mod+Grave".spawn = scratchpad;
    XF86MonBrightnessUp = noctaliaMsg [ "brightness-up" ] // {
      _props.allow-when-locked = true;
    };
    XF86MonBrightnessDown = noctaliaMsg [ "brightness-down" ] // {
      _props.allow-when-locked = true;
    };
  };

  nyxuriSettings = import (assets + "/settings.nix");
  variants = {
    ${themes.amber} = ../themes/lukasz-sz96/nixos-config/niri.nix;
    ${themes.noctara} = ../themes/deadduck-09/noctara-dots/niri.nix;
  };
  themeSettings =
    if isNyxuri then
      nyxuriSettings
    else
      lib.getAttrs [
        "environment"
        "hotkey-overlay"
        "prefer-no-csd"
        "debug"
        "gestures"
      ] nyxuriSettings
      // import variants.${cfg.theme} {
        inherit
          lib
          mkRule
          noctaliaMsg
          fileManager
          ;
      };
in
{
  options.myHome.desktop.niri.components.niri = {
    enable = lib.mkEnableOption "niri configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (builtins.attrValues themes));
      default = null;
    };
    effects = lib.mkOption {
      type = lib.types.enum [
        "default"
        "xray-blur"
      ];
      default = "default";
      description = "Nyxuri effects part";
    };
    glow = lib.mkOption {
      type = lib.types.enum (builtins.attrNames glows);
      default = "default";
      description = "Nyxuri focus ring and glow part";
    };
    layout = lib.mkOption {
      type = lib.types.enum (builtins.attrNames layouts);
      default = "expressive";
      description = "Nyxuri layout part";
    };
  };

  config = lib.mkIf enabled {
    assertions = [
      {
        assertion = noctalia.enable && noctalia.theme == cfg.theme;
        message = "myHome.desktop.niri.components.niri requires components.noctalia (binds dispatch to Noctalia)";
      }
    ];
    # The NixOS module already installs the session units, portals, and xwayland-satellite.
    wayland.windowManager.niri = {
      enable = true;
      systemd.enable = false;
      portalPackage = null;
      xwaylandSatellitePackage = null;
      settings = lib.mkMerge [
        (lib.mapAttrsRecursive (_: lib.mkDefault) themeSettings)
        (lib.mkIf isNyxuri {
          # niri applies rules in order, so application rules follow the global ones.
          _children =
            effectRules {
              opacity = 0.9;
              unfocused = 0.85;
              blur = true;
              xray = cfg.effects == "xray-blur";
            }
            ++ [
              {
                blur = {
                  passes = 3;
                  offset = 2.3;
                  noise = 0.001;
                  saturation = 2;
                };
              }
              {
                include = {
                  _args = [ eyecareFile ];
                  _props.optional = true;
                };
              }
              {
                window-rule = {
                  geometry-corner-radius = layouts.${cfg.layout}.radius;
                  clip-to-geometry = true;
                  draw-border-with-background = false;
                };
              }
            ]
            ++ map (mkRule "layer-rule") rules.layer
            ++ map (mkRule "window-rule") rules.window;
          binds = lib.mapAttrs (_: lib.mkDefault) (import (assets + "/binds.nix") // shellBinds);
          layout = {
            gaps = lib.mkDefault layouts.${cfg.layout}.gaps;
          }
          // lib.mapAttrsRecursive (_: lib.mkDefault) glows.${cfg.glow};
        })
        {
          screenshot-path = lib.mkDefault "${config.xdg.userDirs.pictures}/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";
          spawn-at-startup = "noctalia";
        }
      ];
      extraConfig = lib.mkMerge [
        # Saved by nwg-displays. niri uses the first block per output, so this precedes the host default.
        ''include optional=true "${configDir}/monitor.kdl"''
        (lib.mkIf (monitorConfig != null) monitorConfig)
        # Noctalia renders these palettes at runtime; they override the static colors above.
        (lib.mkIf (
          isNyxuri && cfg.glow == "glow-material-you"
        ) ''include optional=true "${configDir}/colors.kdl"'')
        ''include optional=true "${configDir}/noctalia.kdl"''
      ];
    };
    # Replaces the regular file left by the reconciled configuration.
    xdg.configFile."niri/config.kdl".force = true;

    systemd.user.services.nyxuri-eyecare = lib.mkIf isNyxuri {
      Unit = {
        Description = "Warm screen without window transparency";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        RuntimeDirectory = "nyxuri-eyecare";
        ExecStartPre = eyecareStart;
        ExecStart = "${lib.getExe pkgs.wlsunset} -T 6500 -t 5500 -d 0.3 -S 00:00 -s 00:00";
        ExecStopPost = eyecareStop;
      };
    };

    home.packages =
      with pkgs;
      [
        wireplumber
        wl-clipboard
        mission-center
        nwg-displays
        adwaita-icon-theme
      ]
      ++ lib.optional (!luciole) nautilus
      ++ lib.optional (!isNyxuri) pkgs.bibata-cursors;
  };
}
