{ lib }:
extra:
let
  # ANSI names follow the palette Noctalia renders for the terminal.
  palette = {
    "235" = "white";
    "240" = "black";
    "243" = "white";
    "244" = "red";
    "245" = "bright-black";
    "252" = "bright-black";
    "255" = "white";
  };
  replacements = palette // extra;
in
lib.mapAttrsRecursive (
  _: value:
  if lib.isString value then
    lib.replaceStrings (lib.attrNames replacements) (lib.attrValues replacements) value
  else
    value
) (import ./starship.nix { inherit lib; })
