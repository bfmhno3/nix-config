_final: prev: {
  qq = prev.qq.overrideAttrs (
    _:
    prev.lib.optionalAttrs (prev.stdenv.hostPlatform.system == "x86_64-linux") {
      version = "3.2.36-2026-12-16";
      # Tencent removed the 3.2.34 deb that nixpkgs still pins, and direct URLs
      # answer 403 unless signed by its URL-signing API (same request as
      # pkgs/by-name/qq/qq/package.nix). Drop this once nixpkgs ships >= 3.2.36.
      src =
        prev.runCommandLocal "QQ_3.2.36_261216_amd64_01.deb"
          {
            outputHash = "sha256-aNp9YaB5j3nmV4j7jAdJfhgAlUw7cRDlEKV20hMS9Iw=";
            outputHashMode = "flat";
            nativeBuildInputs = [
              prev.curl
              prev.jq
              prev.cacert
            ];
          }
          ''
            signedUrl=$(
              curl -fsS --retry 5 --retry-all-errors -X POST "https://im.qq.com/http2rpc/gotrpc/noauth/trpc.qqntv2.urlsign.UrlSign/GetSign" \
                -H "Content-Type: application/json" \
                -H 'x-oidb: {"uint32_command":"0x9b8e","uint32_service_type":1}' \
                -d '{"url":"https://qqdl.gtimg.cn/qqfile/QQNTV2/9.9.38/release/1f13231a/QQ_3.2.36_261216_amd64_01.deb"}' \
                | jq -er '.data.url'
            )
            curl -fL --retry 5 --retry-all-errors -o "$out" "$signedUrl"
          '';
    }
  );
}
