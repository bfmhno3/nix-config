{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.myHome.desktop.niri.components.noctalia;
  nyxmellow = config.myHome.desktop.niri.components.nyxmellow;
  theme = "ech678/Nyxuri";
  enabled = cfg.enable && cfg.theme == theme;
  nyxmellowEnabled = nyxmellow.enable && nyxmellow.theme == theme;
  src = "${inputs.nyxuri}/plugins/noctalia";
  themeSrc = "${inputs.nyxuri}/plugins/theme";

  nyxuriCli =
    pkgs.runCommandLocal "nyxuri-cli"
      {
        nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
      }
      ''
        mkdir -p "$out/share/nyxuri" "$out/bin"
        cp -r ${inputs.nyxuri}/nyxuri ${inputs.nyxuri}/plugins ${inputs.nyxuri}/CHANGELOG.md "$out/share/nyxuri/"
        chmod -R u+w "$out/share/nyxuri"
        touch "$out/share/nyxuri/.system-install"
        substituteInPlace "$out/share/nyxuri/nyxuri/launcher.sh" \
          --replace-fail '#!/usr/bin/env bash' '#!${pkgs.bash}/bin/bash' \
          --replace-fail 'exec python3 ' 'exec ${pkgs.python3}/bin/python3 '
        chmod 0755 "$out/share/nyxuri/nyxuri/launcher.sh"
        makeBinaryWrapper "$out/share/nyxuri/nyxuri/launcher.sh" "$out/bin/nyxuri" \
          --prefix PATH : ${
            lib.makeBinPath [
              pkgs.coreutils
              pkgs.glib
              pkgs.niri
              pkgs.noctalia
              pkgs.procps
              pkgs.systemd
              pkgs.xdg-user-dirs
            ]
          } \
          --prefix XDG_DATA_DIRS : "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
      '';

  upstream = lib.importTOML "${src}/noctalia-config.toml";
  wallpaperDir = "${config.xdg.userDirs.pictures}/Wallpapers";
  replaceHome = lib.replaceStrings [ "/home/user" ] [ config.home.homeDirectory ];
  # NyxMellow template inputs exist only when the NyxMellow component installs them.
  userTemplates =
    lib.mapAttrs
      (
        _: t:
        t
        // {
          input_path = replaceHome t.input_path;
          output_path = replaceHome t.output_path;
        }
      )
      (
        lib.filterAttrs (
          n: _: (nyxmellowEnabled || !lib.hasPrefix "nyxmellow_" n) && n != "nyxuri_mango"
        ) upstream.theme.templates.user
      );
  base = upstream // {
    hooks =
      assert lib.assertMsg (
        upstream.hooks.theme_mode_changed == "nyxuri theme sync"
      ) "Nyxuri theme hook changed upstream; review noctalia.nix";
      upstream.hooks // { theme_mode_changed = "${nyxuriCli}/bin/nyxuri theme sync"; };
    theme = upstream.theme // {
      templates = upstream.theme.templates // {
        builtin_ids =
          upstream.theme.templates.builtin_ids ++ lib.optional config.myHome.apps.luciole.enable "luciole";
        user = userTemplates;
      };
    };
    wallpaper = upstream.wallpaper // {
      directory = wallpaperDir;
    };
    plugin_settings = upstream.plugin_settings // {
      "noctalia/mpvpaper" = upstream.plugin_settings."noctalia/mpvpaper" // {
        video_directory = "${wallpaperDir}/video";
      };
    };
  };
  configFile = (pkgs.formats.toml { }).generate "noctalia-config.toml" (
    lib.recursiveUpdate base cfg.settings
  );

  staged = pkgs.runCommandLocal "nyxuri-noctalia" { } ''
    d="$out/source/.config/noctalia"
    t="$out/source/.config/nyxuri/templates"
    s="$out/seed/.config/noctalia"
    mkdir -p "$d" "$t" "$s/tools"
    cp -r ${src}/. "$d"
    cp ${themeSrc}/gtk-3.0.css ${themeSrc}/gtk-4.0.css ${themeSrc}/niri-glow-material-you.kdl ${themeSrc}/palette.toml "$t/"
    chmod -R u+w "$out"
    rm -rf "$d/manifest.toml" "$d/README.md" "$d/hooks"
    cp ${configFile} "$d/noctalia-config.toml"

    substituteInPlace "$d/wallpaper-hook.sh" "$d/mpvpaper-sync.sh" \
      --replace-fail '#!/bin/bash' '#!/usr/bin/env bash'
    substituteInPlace "$d/tools/orbit-launcher.py" "$d/tools/wallpaper-picker.py" \
      --replace-fail '#!/usr/bin/env python3' '#!${pkgs.nyxuri-python}/bin/python3'

    mv "$d/tools/orbit-items__custom__.toml" "$s/tools/"
    ${lib.optionalString (cfg.orbitItems != null) ''
      cp ${pkgs.writeText "orbit-items__custom__.toml" cfg.orbitItems} "$d/tools/orbit-items__custom__.toml"
      rm "$s/tools/orbit-items__custom__.toml"
    ''}

    chmod 0755 "$d/wallpaper-hook.sh" "$d/mpvpaper-sync.sh" "$d"/tools/*.py
  '';
  reconcile = import ../../common/reconcile.nix { inherit config lib pkgs; };
  noctaliaBin = "${pkgs.noctalia}/bin/noctalia";
in
{
  options.myHome.desktop.niri.components.noctalia = {
    enable = lib.mkEnableOption "Nyxuri Noctalia shell configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
    settings = lib.mkOption {
      type = lib.types.attrs;
      default = { };
      description = "Noctalia settings merged recursively over the Nyxuri noctalia-config.toml";
    };
    orbitItems = lib.mkOption {
      type = lib.types.nullOr lib.types.lines;
      default = null;
      description = "Orbit tools/orbit-items__custom__.toml; null keeps the local file";
    };
  };

  config = {
    home.packages = lib.mkIf enabled (
      with pkgs;
      [
        noctalia
        nyxuriCli
        adw-gtk3
        glib
        ffmpeg
        inotify-tools
        jq
        mpvpaper
        libnotify
      ]
    );
    home.activation = lib.mkMerge [
      (reconcile {
        name = "reconcileNyxuriNoctalia";
        scope = "nyxuri";
        component = "noctalia";
        inherit enabled;
        source = "${staged}/source";
        seed = "${staged}/seed";
        identity = "${theme}:${staged}";
      })
      {
        # Reconcile overwrites Noctalia's in-place kitty and starship palette edits; re-render them in a running session.
        refreshNyxuriTemplates = lib.mkIf enabled (
          config.lib.dag.entryAfter
            [
              "linkGeneration"
              "reconcileNyxuriNiri"
              "reconcileNyxuriNoctalia"
              "reconcileNyxuriKitty"
              "reconcileNyxuriStarship"
            ]
            ''
              if [[ -v DRY_RUN ]]; then
                echo 'Would run refreshNyxuriTemplates'
              else
                (
                  export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(${pkgs.coreutils}/bin/id -u)}"
                  if ${noctaliaBin} msg status >/dev/null 2>&1; then
                    ${noctaliaBin} msg config-reload >/dev/null 2>&1 || true
                    ${noctaliaBin} msg templates-apply >/dev/null 2>&1 || true
                  fi
                )
              fi
            ''
        );
      }
    ];
  };
}
