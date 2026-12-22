{ metaRulesSrc }:
final: prev:
prev.lib.composeManyExtensions [
  (import ./packages.nix { inherit metaRulesSrc; })
  (import ./eudic.nix)
  (import ./qq.nix)
  (import ./wechat.nix)
] final prev
