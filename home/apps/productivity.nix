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
      kdePackages.kate
      easytier
      texlive.combined.scheme-full
      google-drive-ocamlfuse
      zotero
      obsidian
      typora
      unstable.drawio
      unstable.freecad
      imhex
      inkscape
      rpi-imager
      zeal
      zed-editor
      serial-studio
      lceda-pro
      tio
      thunar
    ];
  };
}
