{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.hyprland.components.hyprland;
  inherit (config.myHome.desktop.hyprland) monitorConfig;
  theme = "end-4/dots-hyprland";
  assets = ../themes/end-4/dots-hyprland/hyprland;
  inherit (lib.generators) mkLuaInline;

  ii = "${pkgs.illogical-impulse}/share/quickshell/ii";
  share = "${pkgs.illogical-impulse}/share/illogical-impulse";
  generatedDir = "${config.xdg.stateHome}/quickshell/user/generated/hypr";
  firstAvailable =
    commands:
    "${ii}/scripts/hyprland/launch_first_available.sh ${
      lib.concatMapStringsSep " " (c: "'${c}'") commands
    }";

  settings = import (assets + "/settings.nix") { inherit lib; };
in
{
  options.myHome.desktop.hyprland.components.hyprland = {
    enable = lib.mkEnableOption "Illogical Impulse Hyprland configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
    apps =
      lib.mapAttrs
        (
          name: default:
          lib.mkOption {
            type = lib.types.str;
            inherit default;
            description = "Shell command that opens the ${name} application";
          }
        )
        {
          terminal = firstAvailable [
            "foot"
            "kitty -1"
            "alacritty"
            "wezterm"
            "konsole"
            "kgx"
            "uxterm"
            "xterm"
          ];
          fileManager = firstAvailable [
            "dolphin"
            "nautilus"
            "nemo"
            "thunar"
            "kitty -1 fish -c yazi"
          ];
          browser = firstAvailable [
            "google-chrome-stable"
            "zen-browser"
            "firefox"
            "brave"
            "chromium"
            "microsoft-edge-stable"
            "opera"
            "librewolf"
          ];
          codeEditor = firstAvailable [
            "windsurf"
            "antigravity"
            "code"
            "codium"
            "cursor"
            "zed"
            "zedit"
            "zeditor"
            "kate"
            "gnome-text-editor"
            "emacs"
            "command -v nvim && kitty -1 nvim"
            "command -v micro && kitty -1 micro"
          ];
          officeSoftware = firstAvailable [
            "wps"
            "onlyoffice-desktopeditors"
            "libreoffice"
          ];
          textEditor = firstAvailable [
            "kate"
            "gnome-text-editor"
            "emacs"
          ];
          volumeMixer = firstAvailable [
            "pavucontrol-qt"
            "pavucontrol"
          ];
          settings = "XDG_CURRENT_DESKTOP=gnome ${
            firstAvailable [
              "qs -p ${ii}/settings.qml"
              "systemsettings"
              "gnome-control-center"
              "better-control"
            ]
          }";
          taskManager = firstAvailable [
            "gnome-system-monitor"
            "plasma-systemmonitor --page-name Processes"
            "command -v btop && kitty -1 fish -c btop"
          ];
        };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    wayland.windowManager.hyprland = {
      enable = true;
      # Keeps the compositor and hyprctl on the version of the NixOS session.
      package = osConfig.programs.hyprland.package;
      portalPackage = null;
      configType = "lua";
      # Quickshell and the systemd user services launch applications, so they need the session PATH.
      systemd.variables = [ "--all" ];
      settings = lib.mkMerge [
        (settings // { config = lib.mapAttrsRecursive (_: lib.mkDefault) settings.config; })
        (import (assets + "/rules.nix"))
        {
          workspace_in_group._var = mkLuaInline ''
            function(i)
              return math.floor((hl.get_active_workspace().id - 1) / 10) * 10 + i
            end'';
          zoom._var = mkLuaInline ''
            function(value)
              local factor = hl.get_config("cursor:zoom_factor") + value
              hl.config({ cursor = { zoom_factor = math.max(1.0, math.min(3.0, factor)) } })
            end'';
          bind = import (assets + "/binds.nix") {
            inherit lib;
            inherit (cfg) apps;
            scripts = "${ii}/scripts";
          };
          on = [
            {
              _args = [
                "hyprland.start"
                (mkLuaInline ''function() hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24") end'')
              ];
            }
          ];
        }
      ];
      submaps.virtual-machine.settings.bind = [
        {
          _args = [
            "SUPER + ALT + F1"
            (mkLuaInline ''
              function()
                if hl.get_current_submap() == "virtual-machine" then
                  hl.dispatch(hl.dsp.exec_cmd("notify-send 'Exited Virtual Machine submap' 'Keybinds re-enabled' -a 'Hyprland'"))
                  hl.dispatch(hl.dsp.submap("reset"))
                else
                  hl.dispatch(hl.dsp.exec_cmd("notify-send 'Entered Virtual Machine submap' 'Keybinds disabled. hit SUPER+ALT+F1 to escape' -a 'Hyprland'"))
                  hl.dispatch(hl.dsp.submap("virtual-machine"))
                end
              end'')
            { submap_universal = true; }
          ];
        }
      ];
      extraConfig = lib.mkMerge [
        monitorConfig
        # matugen and the settings UI rewrite these at runtime; Hyprland watches required files.
        (lib.mkAfter ''
          local state_home = os.getenv("XDG_STATE_HOME") or os.getenv("HOME") .. "/.local/state"
          require(state_home .. "/quickshell/user/generated/hypr/colors.lua")
          require(state_home .. "/quickshell/user/generated/hypr/overrides.lua")
        '')
      ];
    };

    myHome.desktop.hyprland.components.matugen.templates.hyprland = {
      input = "${share}/templates/hyprland/colors.lua";
      output = "${generatedDir}/colors.lua";
      seed = "${share}/seeds/colors.lua";
    };
    home.activation.seedHyprlandOverrides =
      lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
        ''
          [[ -e ${generatedDir}/overrides.lua ]] || run install -Dm644 /dev/null ${generatedDir}/overrides.lua
        '';

    home.packages = [ pkgs.bibata-cursors ];
  };
}
