{
  config,
  inputs,
  lib,
  ...
}:
let
  cfg = config.myHome.apps.axolotlLauncher;
in
{
  imports = [ inputs.axolotl-launcher.homeModules ];

  options.myHome.apps.axolotlLauncher.enable = lib.mkEnableOption "Axolotl Launcher";

  config = lib.mkIf cfg.enable {
    programs.axolotl-launcher.enable = true;
  };
}
