{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.hyprland.components.matugen;
  theme = "end-4/dots-hyprland";
  enabled = cfg.enable && cfg.theme == theme;
  templates = "${pkgs.illogical-impulse}/share/illogical-impulse/templates";
  generated = "${config.xdg.stateHome}/quickshell/user/generated";
  inherit (config.xdg) configHome;
  seeded = lib.filterAttrs (_: template: template.seed != null) cfg.templates;
in
{
  options.myHome.desktop.hyprland.components.matugen = {
    enable = lib.mkEnableOption "Illogical Impulse wallpaper color generation";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
    templates = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            input = lib.mkOption {
              type = lib.types.str;
              description = "matugen template";
            };
            output = lib.mkOption {
              type = lib.types.str;
              description = "Absolute path matugen renders to; must be writable at runtime";
            };
            seed = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Initial output, installed when the output does not exist";
            };
          };
        }
      );
      default = { };
      description = "Color templates rendered on every wallpaper or light/dark change";
    };
  };

  config = lib.mkMerge [
    (lib.mkIf enabled {
      myHome.desktop.hyprland.components.matugen.templates = {
        m3colors = {
          input = "${templates}/colors.json";
          output = "${generated}/colors.json";
        };
        kde_colors = {
          input = "${templates}/kde/color.txt";
          output = "${generated}/color.txt";
        };
        wallpaper = {
          input = "${templates}/wallpaper.txt";
          output = "${generated}/wallpaper/path.txt";
        };
        gtk3 = {
          input = "${templates}/gtk-3.0/gtk.css";
          output = "${configHome}/gtk-3.0/gtk.css";
        };
        gtk4 = {
          input = "${templates}/gtk-4.0/gtk.css";
          output = "${configHome}/gtk-4.0/gtk.css";
        };
      };
      xdg.configFile."matugen/config.toml".source = (pkgs.formats.toml { }).generate "matugen.toml" {
        config.version_check = false;
        templates = lib.mapAttrs (_: template: {
          input_path = template.input;
          output_path = template.output;
        }) cfg.templates;
      };
      home.packages = [
        pkgs.matugen
        pkgs.adw-gtk3
      ];
    })
    # Consumers include their output unconditionally, so it must exist even without matugen.
    (lib.mkIf (seeded != { }) {
      home.activation.seedMatugenOutputs =
        lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ]
          (
            lib.concatMapStrings (
              { seed, output, ... }:
              ''
                [[ -e ${output} ]] || run install -Dm644 ${seed} ${output}
              ''
            ) (builtins.attrValues seeded)
          );
    })
  ];
}
