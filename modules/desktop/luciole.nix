{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.mySystem.desktop.luciole;
in
{
  options.mySystem.desktop.luciole.enable =
    lib.mkEnableOption "Luciole file manager system integration";

  config = lib.mkIf cfg.enable {
    # Trash, remote folders, and removable-drive mounting.
    services.gvfs.enable = true;
    services.udisks2.enable = true;
    # The portal frontend finds FileChooser backends only through extraPortals.
    xdg.portal.extraPortals = [ inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  };
}
