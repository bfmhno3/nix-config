final: prev:
prev.lib.composeManyExtensions [
  (import ./packages.nix)
  (import ./qq.nix)
  (import ./wechat.nix)
] final prev
