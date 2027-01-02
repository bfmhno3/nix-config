{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.myHome.desktop.compositors) niri;
  inherit (config.myHome.desktop.shells) noctalia;
  eyecareFile = "${config.xdg.stateHome}/nyxuri/eyecare.kdl";

  eyecareEffects = pkgs.writeText "eyecare.kdl" (
    lib.hm.generators.toKDL { } {
      _children = import ../../themes/ech678/nyxuri/niri/effect-rules.nix {
        opacity = 1.0;
        unfocused = 1.0;
        blur = false;
        xray = false;
      };
      blur.off = { };
    }
  );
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
in
{
  config = lib.mkIf (niri.enable && noctalia.enable && niri.theme == "ech678/Nyxuri") {
    wayland.windowManager.niri.settings = {
      binds."Mod+N".spawn = lib.mkDefault eyecareToggle;
      _children = [
        {
          include = {
            _args = [ eyecareFile ];
            _props.optional = true;
          };
        }
      ];
    };

    systemd.user.services.nyxuri-eyecare = {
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
  };
}
