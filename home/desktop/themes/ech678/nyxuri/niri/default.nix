{
  lib,
  pkgs,
  fileManager,
  effects,
  glow,
  layout,
}:
let
  inherit (import ./parts.nix) layouts glows;
in
{
  settings = lib.recursiveUpdate (import ./settings.nix) {
    layout = glows.${glow} // {
      inherit (layouts.${layout}) gaps;
    };
  };
  globals =
    import ./effect-rules.nix {
      opacity = 0.9;
      unfocused = 0.85;
      blur = true;
      xray = effects == "xray-blur";
    }
    ++ [
      {
        blur = {
          passes = 3;
          offset = 2.3;
          noise = 0.001;
          saturation = 2;
        };
      }
      {
        window-rule = {
          geometry-corner-radius = layouts.${layout}.radius;
          clip-to-geometry = true;
          draw-border-with-background = false;
        };
      }
    ];
  rules = import ./rules.nix;
  binds = import ./binds.nix { inherit lib pkgs fileManager; };
  packages = [ ];
}
