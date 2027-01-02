_final: prev: {
  wechat = prev.wechat.overrideAttrs (
    old:
    prev.lib.optionalAttrs (prev.stdenv.hostPlatform.system == "x86_64-linux") {
      # nixpkgs fetches the pinned deb only from the Wayback Machine, which
      # rate-limits CI runners (HTTP 429). Upstream's unversioned URL serves the
      # same deb until the next release; drop this once nixpkgs has a mirror
      # that CI can reach.
      src = prev.fetchurl {
        url = "https://dldir1v6.qq.com/weixin/Universal/Linux/WeChatLinux_x86_64.deb";
        hash = old.src.outputHash;
      };
    }
  );
}
