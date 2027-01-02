{
  lib,
  pkgs,
  fileManager,
  ...
}:
{
  settings = import ./settings.nix;
  globals = [
    {
      blur = {
        passes = 2;
        offset = 3.0;
        noise = 0.03;
        saturation = 1.0;
      };
    }
  ];
  rules = import ./rules.nix;
  binds = import ./binds.nix { inherit lib fileManager; };
  packages = [ pkgs.bibata-cursors ];
}
