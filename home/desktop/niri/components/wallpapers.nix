{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.niri.components.wallpapers;
  theme = "ech678/Nyxuri";
in
{
  options.myHome.desktop.niri.components.wallpapers = {
    enable = lib.mkEnableOption "Nyxuri wallpapers";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    home.file."${config.xdg.userDirs.pictures}/Wallpapers/lawson_fuji.webp" = {
      source = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/ech678/Nyxuri/0c95db1e773a85eeea9deec16dbafdf981e4c421/plugins/wallpapers/lawson_fuji.webp";
        hash = "sha256-cU2ct9a7Cjw201phBKrTd1MM/8MWfGZUvaTlFRehkLo=";
      };
      # Replaces the copy installed by the former activation script.
      force = true;
    };
  };
}
