{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.productivity;
in
{
  options.myHome.apps.productivity.enable = lib.mkEnableOption "productivity applications";
  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      unstable.google-chrome
      (texliveMedium.withPackages (ps: [ ps.collection-langchinese ]))
      google-drive-ocamlfuse
      obsidian
      typora
      drawio
      unstable.freecad
      imhex
      inkscape
      rpi-imager
      zeal
      zed-editor
      serial-studio
      lceda-pro
      tio
    ];
  };
}
