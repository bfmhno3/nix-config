{ lib }:
let
  glyph = code: builtins.fromJSON ''"\u${code}"'';
in
import ../../end-4/dots-hyprland/recolor-starship.nix { inherit lib; } {
  "243" = "blue";
  "255" = "purple";
  # Arrow separators instead of rounded caps.
  ${glyph "e0b6"} = " ";
  ${glyph "e0b4"} = glyph "e0b0";
}
