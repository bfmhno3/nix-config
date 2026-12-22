_final: prev: {
  wechat = prev.wechat.overrideAttrs (
    old:
    prev.lib.optionalAttrs (prev.stdenv.hostPlatform.system == "x86_64-linux") {
      # The Wayback snapshot nixpkgs pins redirects to an older capture, which
      # fails the hash. Upstream's unversioned URL serves the pinned deb until
      # the next release; drop this once nixpkgs has a working source.
      src = prev.fetchurl {
        url = "https://dldir1v6.qq.com/weixin/Universal/Linux/WeChatLinux_x86_64.deb";
        hash = old.src.outputHash;
      };
    }
  );
}
