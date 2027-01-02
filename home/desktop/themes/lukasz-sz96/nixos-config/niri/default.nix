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
        passes = 3;
        offset = 5.0;
        noise = 0.04;
        saturation = 1.8;
      };
    }
  ];
  rules = import ./rules.nix;
  binds = import ./binds.nix { inherit lib fileManager; };
  packages = [ pkgs.bibata-cursors ];
}
