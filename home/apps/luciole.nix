{
  config,
  inputs,
  lib,
  ...
}:
let
  cfg = config.myHome.apps.luciole;
in
{
  imports = [ inputs.luciole.homeModules.default ];

  options.myHome.apps.luciole.enable = lib.mkEnableOption "Luciole as the default file manager";

  config = lib.mkIf cfg.enable {
    programs.luciole.enable = true;
    # Nautilus ships the generic org.freedesktop.FileManager1.service; a user-level copy wins over system directories.
    xdg.dataFile."dbus-1/services/org.freedesktop.FileManager1.service".source =
      "${config.programs.luciole.package}/share/dbus-1/services/dev.noctalia.luciole.FileManager1.service";
  };
}
