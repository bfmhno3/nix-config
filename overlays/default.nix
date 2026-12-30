{ metaRulesSrc }:
final: prev:
prev.lib.composeManyExtensions [
  (import ./packages.nix { inherit metaRulesSrc; })
  (import ./eudic.nix)
  (import ./linux-firmware.nix)
  (import ./qq.nix)
  (import ./wechat.nix)
] final prev
