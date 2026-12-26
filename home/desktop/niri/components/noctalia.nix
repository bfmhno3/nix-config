{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.niri.components.noctalia;
  inherit (config.myHome.desktop.niri.components) kitty niri nyxmellow;
  theme = "ech678/Nyxuri";
  enabled = cfg.enable && cfg.theme == theme;
  uses = component: component.enable && component.theme == theme;
  assets = ../themes/ech678/nyxuri;
  templates = assets + "/templates";
  inherit (config.xdg) configHome dataHome;

  # Noctalia's sync_color_scheme covers the portal color scheme; GTK 3 and Chromium also need these.
  syncGtkTheme = lib.getExe (
    pkgs.writeShellApplication {
      name = "nyxuri-sync-gtk-theme";
      runtimeInputs = [
        pkgs.coreutils
        pkgs.crudini
        pkgs.dconf
      ];
      text = ''
        if [[ $NOCTALIA_THEME_MODE == light ]]; then
          theme=adw-gtk3 dark=false
        else
          theme=adw-gtk3-dark dark=true
        fi
        dconf write /org/gnome/desktop/interface/gtk-theme "'$theme'"
        for version in gtk-3.0 gtk-4.0; do
          mkdir -p "${configHome}/$version"
          crudini --set "${configHome}/$version/settings.ini" Settings gtk-theme-name "$theme"
          crudini --set "${configHome}/$version/settings.ini" Settings gtk-application-prefer-dark-theme "$dark"
        done
      '';
    }
  );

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
  nyxmellowTemplate = file: {
    input_path = "${templates}/nyxmellow/${file}";
    output_path = "${dataHome}/fcitx5/themes/nyxmellow/${file}";
  };
  userTemplates = {
    nyxuri_gtk3 = {
      input_path = "${templates}/gtk-3.0.css";
      output_path = "${configHome}/gtk-3.0/gtk.css";
    };
    nyxuri_gtk4 = {
      input_path = "${templates}/gtk-4.0.css";
      output_path = "${configHome}/gtk-4.0/gtk.css";
    };
  }
  // lib.optionalAttrs (uses kitty) {
    # The built-in kitty template edits kitty.conf, which Home Manager owns.
    nyxuri_kitty = {
      input_path = "${pkgs.noctalia}/share/noctalia/assets/templates/kitty/kitty.conf";
      output_path = "${configHome}/kitty/themes/nyxuri.conf";
      post_hook = "${pkgs.procps}/bin/pkill -USR1 kitty || true";
    };
  }
  // lib.optionalAttrs (uses niri && niri.glow == "glow-material-you") {
    nyxuri_niri_glow = {
      input_path = "${niriGlow}";
      output_path = "${configHome}/niri/colors.kdl";
    };
  }
  // lib.optionalAttrs (uses nyxmellow) {
    nyxmellow_theme = nyxmellowTemplate "theme.conf";
    nyxmellow_panel = nyxmellowTemplate "panel.svg";
    nyxmellow_highlight = nyxmellowTemplate "highlight.svg" // {
      post_hook = "${pkgs.systemd}/bin/busctl --user --auto-start=no call org.fcitx.Fcitx5 /controller org.fcitx.Fcitx.Controller1 ReloadAddonConfig s classicui >/dev/null 2>&1 || true";
    };
  };
  indexed = lib.listToAttrs (
    lib.imap0 (index: name: lib.nameValuePair name (userTemplates.${name} // { inherit index; })) (
      builtins.attrNames userTemplates
    )
  );
  noctaliaBin = lib.getExe pkgs.noctalia;
in
{
  options.myHome.desktop.niri.components.noctalia = {
    enable = lib.mkEnableOption "Nyxuri Noctalia shell configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf enabled {
    programs.noctalia = {
      enable = true;
      settings = lib.mkMerge [
        (lib.mapAttrsRecursive (_: lib.mkDefault) (import (assets + "/noctalia.nix")))
        {
          hooks.theme_mode_changed = lib.mkDefault syncGtkTheme;
          theme.sync_color_scheme = lib.mkDefault true;
          theme.templates = {
            builtin_ids = lib.mkDefault ([ "qt" ] ++ lib.optional config.myHome.apps.luciole.enable "luciole");
            community_ids = lib.mkDefault [ ];
            user = indexed;
          };
          wallpaper.directory = lib.mkDefault "${config.xdg.userDirs.pictures}/Wallpapers";
        }
      ];
    };
    home.packages = [
      pkgs.adw-gtk3
      pkgs.libnotify
    ];
    home.activation.refreshNyxuriTemplates = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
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
    '';
  };
}
