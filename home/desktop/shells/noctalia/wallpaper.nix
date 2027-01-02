{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.shells.noctalia;
  inherit ((import ../../themes).${cfg.theme}.noctalia) wallpaper;
  directory = "${config.xdg.userDirs.pictures}/Wallpapers";
in
{
  config = lib.mkIf cfg.enable {
    home.file."${config.xdg.userDirs.pictures}/Wallpapers/${wallpaper.name}" = {
      source = pkgs.fetchurl { inherit (wallpaper) url hash; };
      # Replaces the copy installed by the former activation script.
      force = true;
    };
    programs.noctalia.settings.wallpaper = {
      directory = lib.mkDefault directory;
    }
    # Noctalia's own state directory keeps the wallpaper chosen by the user.
    // lib.optionalAttrs (cfg.stateHome != null) {
      default.path = lib.mkDefault "${directory}/${wallpaper.name}";
    };
  };
}
