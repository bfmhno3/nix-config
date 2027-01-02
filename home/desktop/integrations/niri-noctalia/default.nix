{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.myHome.desktop.compositors) niri;
  inherit (config.myHome.desktop.shells) noctalia;
  themes = import ../../themes;
  look = themes.${noctalia.theme}.noctalia.niri;
  mkRule = import ../../compositors/niri/rule.nix;
  configDir = "${config.xdg.configHome}/niri";
  materialGlow = niri.theme == "ech678/Nyxuri" && niri.glow == "glow-material-you";

  # nixpkgs wraps the binary, and the kernel truncates its process name to 15 characters.
  restartShell = lib.getExe (
    pkgs.writeShellApplication {
      name = "nyxuri-restart-shell";
      runtimeInputs = [
        pkgs.procps
        pkgs.coreutils
      ];
      text = ''
        pkill -x '\.?noctalia(-wrapp)?' || true
        while pgrep -x '\.?noctalia(-wrapp)?' >/dev/null; do
          sleep 0.1
        done
        exec noctalia
      '';
    }
  );
  noctaliaMsg = args: {
    spawn = [
      "noctalia"
      "msg"
    ]
    ++ args;
  };
  shellBinds = themes.${niri.theme}.niriShellBinds { inherit noctaliaMsg restartShell; };

  niriGlow = pkgs.writeText "niri-glow-material-you.kdl" (
    lib.hm.generators.toKDL { } {
      layout = {
        focus-ring = {
          active-color = "{{ colors.primary.default.hex }}";
          urgent-color = "{{ colors.error.default.hex }}";
        };
        shadow.color = "{{ colors.primary.default.hex }}95";
        tab-indicator = {
          active-color = "{{ colors.primary.default.hex }}";
          inactive-color = "{{ colors.primary_container.default.hex }}";
          urgent-color = "{{ colors.error.default.hex }}";
        };
        insert-hint.color = "{{ colors.primary.default.hex }}80";
      };
    }
  );
in
{
  imports = [ ./eyecare.nix ];

  config = lib.mkIf (niri.enable && noctalia.enable) {
    wayland.windowManager.niri = {
      settings = {
        spawn-at-startup = "noctalia";
        binds = lib.mapAttrs (_: lib.mkDefault) shellBinds;
        layout = lib.mapAttrs (_: lib.mkDefault) look.layout;
        environment = lib.mkIf (noctalia.stateHome != null) {
          NOCTALIA_STATE_HOME = noctalia.stateHome;
        };
        _children =
          map (mkRule "layer-rule") look.layerRules ++ map (mkRule "window-rule") look.windowRules;
      };
      # Noctalia renders these palettes at runtime; they override the static colors above.
      extraConfig = lib.mkMerge [
        (lib.mkIf materialGlow (lib.mkAfter ''include optional=true "${configDir}/colors.kdl"''))
        (lib.mkAfter ''include optional=true "${configDir}/noctalia.kdl"'')
      ];
    };
    myHome.desktop.shells.noctalia.templates.nyxuri_niri_glow = lib.mkIf materialGlow {
      input_path = "${niriGlow}";
      output_path = "${configDir}/colors.kdl";
    };
  };
}
