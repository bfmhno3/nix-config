{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.myHome.desktop.compositors) hyprland;
  inherit (config.myHome.desktop.shells) illogicalImpulse;
  themes = import ../themes;
  ii = "${pkgs.illogical-impulse}/share/quickshell/ii";
  share = "${pkgs.illogical-impulse}/share/illogical-impulse";
  generated = "${config.xdg.stateHome}/quickshell/user/generated";
  generatedDir = "${generated}/hypr";
  shellBinds = themes.${hyprland.theme}.hyprlandShellBinds {
    inherit lib;
    scripts = "${ii}/scripts";
  };
  rules = themes.${illogicalImpulse.theme}.illogicalImpulse.hyprlandRules;
  exec = command: "hl.exec_cmd(${lib.generators.toLua { } command})";
  watchClipboard =
    type:
    exec "wl-paste --type ${type} --watch bash -c 'cliphist store && qs -c ii ipc call cliphistService update'";
in
{
  config = lib.mkIf (hyprland.enable && illogicalImpulse.enable) {
    wayland.windowManager.hyprland = {
      settings = {
        bind = lib.mkBefore shellBinds.bind;
        gesture = lib.mkAfter shellBinds.gesture;
        window_rule = lib.mkAfter rules.window_rule;
        layer_rule = lib.mkAfter rules.layer_rule;
        # Started by the compositor: a systemd restart would drop the lock screen and kill the applications launched from the shell.
        on = lib.mkAfter [
          {
            _args = [
              "hyprland.start"
              (lib.generators.mkLuaInline ''
                function()
                  ${exec "gnome-keyring-daemon --start --components=secrets"}
                  ${exec "qs -c ii"}
                  ${watchClipboard "text"}
                  ${watchClipboard "image"}
                  ${lib.optionalString illogicalImpulse.features.audio (
                    exec "easyeffects --hide-window --service-mode"
                  )}
                  ${lib.optionalString illogicalImpulse.features.wallpaper (
                    exec "bash ${generated}/hypr/scripts/__restore_video_wallpaper.sh"
                  )}
                end'')
            ];
          }
        ];
      };
      # matugen and the settings UI rewrite these at runtime; Hyprland watches required files.
      extraConfig = lib.mkAfter ''
        local state_home = os.getenv("XDG_STATE_HOME") or os.getenv("HOME") .. "/.local/state"
        require(state_home .. "/quickshell/user/generated/hypr/colors.lua")
        require(state_home .. "/quickshell/user/generated/hypr/overrides.lua")
      '';
    };

    myHome.desktop.shells.illogicalImpulse = {
      templates.hyprland = {
        input = "${share}/templates/hyprland/colors.lua";
        output = "${generatedDir}/colors.lua";
        seed = "${share}/seeds/colors.lua";
      };
      settings.apps.volumeMixer = lib.mkDefault hyprland.apps.volumeMixer;
    };

    home.activation.seedHyprlandOverrides =
      lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
        ''
          [[ -e ${generatedDir}/overrides.lua ]] || run install -Dm644 /dev/null ${generatedDir}/overrides.lua
        '';
  };
}
