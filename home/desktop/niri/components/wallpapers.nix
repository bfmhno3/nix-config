{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.myHome.desktop.niri.components.wallpapers;
  theme = "ech678/Nyxuri";
  wallpaperDir = "${config.xdg.userDirs.pictures}/Wallpapers";
  staged = pkgs.runCommandLocal "nyxuri-wallpapers" { } ''
    mkdir -p "$out"
    cp -r ${inputs.nyxuri}/plugins/wallpapers/. "$out/"
    chmod -R u+w "$out"
    rm -rf "$out/manifest.toml" "$out/hooks"
  '';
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
    home.activation.installNyxuriWallpapers = config.lib.dag.entryAfter [ "linkGeneration" ] ''
      if [[ -v DRY_RUN ]]; then
        echo 'Would run installNyxuriWallpapers'
      else
        (
          ${pkgs.coreutils}/bin/mkdir -p "${wallpaperDir}/video"
          ${pkgs.coreutils}/bin/cp --update=none --no-preserve=mode ${staged}/* "${wallpaperDir}/"
        )
      fi
    '';
  };
}
