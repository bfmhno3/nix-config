{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.learning;
in
{
  options.myHome.apps.learning.enable = lib.mkEnableOption "study applications";
  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      anki
      zotero
      goldendict-ng
      xournalpp
      foliate
      eudic
      eusoft-ting-en
    ];
  };
}
