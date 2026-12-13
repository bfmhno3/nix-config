{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  luciole = config.myHome.apps.luciole;
  cfg = config.myHome.desktop.niri.components.niri;
  noctalia = config.myHome.desktop.niri.components.noctalia;
  monitorConfig = config.myHome.desktop.niri.monitorConfig;
  theme = "ech678/Nyxuri";
  enabled = cfg.enable && cfg.theme == theme;
  src = "${inputs.nyxuri}/plugins/niri";
  gatewaySrc = "${inputs.nyxuri}/nyxuri/data/scripts";
  forms = (builtins.fromTOML (builtins.readFile "${src}/manifest.toml")).forms;
  variants =
    dir:
    map (lib.removeSuffix ".kdl") (builtins.attrNames (builtins.readDir "${src}/__forms__/${dir}"));
  declare =
    file: text:
    lib.optionalString (text != null) ''
      cp ${pkgs.writeText "niri-${file}" text} "$d/${file}"
      rm "$s/${file}"
    '';
  staged = pkgs.runCommandLocal "nyxuri-niri" { nativeBuildInputs = [ pkgs.niri ]; } ''
    d="$out/source/.config/niri"
    g="$out/source/.config/nyxuri/scripts"
    s="$out/seed/.config/niri"
    mkdir -p "$d" "$g" "$s"
    cp -r ${src}/. "$d"
    cp ${gatewaySrc}/session-shell.sh ${gatewaySrc}/shell-action.sh "$g/"
    chmod -R u+w "$out"
    rm -rf "$d/__forms__" "$d/manifest.toml"

    cp ${src}/__forms__/effects/${cfg.effects}.kdl "$d/effects_normal.kdl"
    cp ${src}/__forms__/glow/${cfg.glow}.kdl "$d/glow.kdl"
    cp ${src}/__forms__/layout/${cfg.layout}.kdl "$d/layout.kdl"

    # config.kdl includes effects.kdl unconditionally, and toggle-eyecare.sh owns the symlink at runtime.
    for f in monitor.kdl effects.kdl colors.kdl __custom__.kdl input__custom__.kdl; do
      mv "$d/$f" "$s/$f"
    done
    ${declare "monitor.kdl" monitorConfig}
    ${declare "__custom__.kdl" cfg.customConfig}
    ${declare "input__custom__.kdl" cfg.inputConfig}

    substituteInPlace "$d/scripts/toggle-eyecare.sh" "$d/scripts/niri-scratch-toggle.sh" \
      --replace-fail '#!/bin/bash' '#!/usr/bin/env bash'
    substituteInPlace "$d/scripts/niri-scratch-menu.py" \
      --replace-fail '#!/usr/bin/env python3' '#!${pkgs.nyxuri-python}/bin/python3'
    # Fcitx 5 autostarts from its NixOS user service. The copy spawned here
    # races it for the org.fcitx.Fcitx5 D-Bus name, and the loser exits with
    # every addon unloaded, which left the session with a working input method
    # but no candidate window.
    substituteInPlace "$d/config.kdl" \
      --replace-fail 'screenshot-path "~/Pictures/Screenshots/' 'screenshot-path "${config.xdg.userDirs.pictures}/Screenshots/' \
      --replace-fail 'spawn-at-startup "sh" "-c" "command -v fcitx5 >/dev/null 2>&1 && exec fcitx5 -d"' '// started by the fcitx5 user service'
    ${lib.optionalString luciole.enable ''
      substituteInPlace "$d/binds.kdl" \
        --replace-fail 'Mod+E { spawn "nautilus"; }' 'Mod+E { spawn "luciole"; }'
      substituteInPlace "$d/rules.kdl" \
        --replace-fail 'match app-id=r"^nautilus$"' 'match app-id=r"^dev\.noctalia\.luciole$"' \
        --replace-fail 'match app-id=r"^xdg-desktop-portal-(gnome|gtk)$"' 'match app-id=r"^(xdg-desktop-portal-(gnome|gtk)|dev\.noctalia\.luciole-chooser)$"'
      substituteInPlace "$d/scripts/niri-scratch-toggle.sh" \
        --replace-fail 'APP_ID="org.gnome.Nautilus"' 'APP_ID="dev.noctalia.luciole"' \
        --replace-fail 'niri msg action spawn -- nautilus --new-window' 'niri msg action spawn -- luciole'
    ''}
    chmod 0755 "$d"/scripts/* "$g"/*

    export HOME="$TMPDIR"
    v="$(mktemp -d)"
    cp -a "$d/." "$v/"
    cp -an "$s/." "$v/"
    niri validate -c "$v/config.kdl"
  '';
  reconcile = import ../../common/reconcile.nix { inherit config lib pkgs; };
in
{
  options.myHome.desktop.niri.components.niri = {
    enable = lib.mkEnableOption "Nyxuri niri configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
    effects = lib.mkOption {
      type = lib.types.enum (variants "effects");
      default = forms.effects.default;
      description = "Nyxuri effects part";
    };
    glow = lib.mkOption {
      type = lib.types.enum (variants "glow");
      default = forms.glow.default;
      description = "Nyxuri focus ring and glow part";
    };
    layout = lib.mkOption {
      type = lib.types.enum (variants "layout");
      default = forms.layout.default;
      description = "Nyxuri layout part";
    };
    customConfig = lib.mkOption {
      type = lib.types.nullOr lib.types.lines;
      default = null;
      description = "niri __custom__.kdl; null keeps the local file";
    };
    inputConfig = lib.mkOption {
      type = lib.types.nullOr lib.types.lines;
      default = null;
      description = "niri input__custom__.kdl; null keeps the local file";
    };
  };

  config = {
    assertions = [
      {
        assertion = !enabled || (noctalia.enable && noctalia.theme == theme);
        message = "myHome.desktop.niri.components.niri requires components.noctalia (session-shell.sh and binds dispatch to Noctalia)";
      }
    ];
    home.packages = lib.mkIf enabled (
      with pkgs;
      [
        jq
        tmux
        util-linux
        libnotify
        wlsunset
        wireplumber
        ddcutil
        brightnessctl
        procps
        wl-clipboard
        mission-center
        adwaita-icon-theme
        xdg-user-dirs
      ]
      ++ lib.optional (!luciole.enable) pkgs.nautilus
    );
    home.activation = reconcile {
      name = "reconcileNyxuriNiri";
      scope = "nyxuri";
      component = "niri";
      inherit enabled;
      source = "${staged}/source";
      seed = "${staged}/seed";
      identity = "${theme}:${staged}";
    };
  };
}
