{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.niri.components.wallpapers;
  themes = import ../themes/names.nix;
  enabled = cfg.enable && cfg.theme != null;
  wallpapers = {
    ${themes.nyxuri} = {
      name = "lawson_fuji.webp";
      url = "https://raw.githubusercontent.com/ech678/Nyxuri/0c95db1e773a85eeea9deec16dbafdf981e4c421/plugins/wallpapers/lawson_fuji.webp";
      hash = "sha256-cU2ct9a7Cjw201phBKrTd1MM/8MWfGZUvaTlFRehkLo=";
    };
    ${themes.amber} = {
      name = "arashiyama-autumn.jpg";
      url = "https://upload.wikimedia.org/wikipedia/commons/c/c2/Arashiyama%2C_Part_II_-_Arashiyama7534.jpg";
      hash = "sha256-wLAR7yJMPVfsTOrUVcmznk8mOVZdFcb/6KVRq49Cfhs=";
    };
    ${themes.noctara} = {
      name = "noctara-wall.png";
      url = "https://raw.githubusercontent.com/deadduck-09/Noctara-Dots/6d8ca934b7588530ae52d9ba1c26134159b091ab/Pictures/Wallpapers/noctara-wall.png";
      hash = "sha256-bN/D8AM7Eh9HfHLjhHGS/P6ezRO9UXVwv1VPQqRgp5o=";
    };
  };
  wallpaper = wallpapers.${cfg.theme};
in
{
  options.myHome.desktop.niri.components.wallpapers = {
    enable = lib.mkEnableOption "niri wallpapers";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (builtins.attrValues themes));
      default = null;
    };
  };

  config = lib.mkMerge [
    (lib.mkIf enabled {
      home.file."${config.xdg.userDirs.pictures}/Wallpapers/${wallpaper.name}" = {
        source = pkgs.fetchurl { inherit (wallpaper) url hash; };
        # Replaces the copy installed by the former activation script.
        force = true;
      };
    })
    (lib.mkIf (enabled && cfg.theme != themes.nyxuri) {
      programs.noctalia.settings.wallpaper.default.path =
        lib.mkDefault "${config.xdg.userDirs.pictures}/Wallpapers/${wallpaper.name}";
    })
  ];
}
