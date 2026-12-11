final: prev:
prev.lib.composeManyExtensions [
  (import ./packages.nix)
  (import ./eudic.nix)
  (import ./qq.nix)
] final prev
