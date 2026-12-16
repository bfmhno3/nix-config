{ meta-rules-dat }:
_final: prev: {
  sparkle = prev.sparkle.override {
    # The service chroots Mihomo, whose loader and sidecar symlink live in the store.
    buildGoModule =
      args:
      (prev.buildGoModule args).overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ../patches/sparkle-service-nix-store.patch ];
      });
    v2ray-domain-list-community = meta-rules-dat;
    v2ray-geoip = meta-rules-dat;
    dbip-country-lite.mmdb = "${meta-rules-dat}/share/GeoIP/country.mmdb";
    dbip-asn-lite.mmdb = "${meta-rules-dat}/share/GeoIP/GeoLite2-ASN.mmdb";
  };
}
