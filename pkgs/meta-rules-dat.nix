{
  lib,
  stdenvNoCC,
  metaRulesSrc,
}:
stdenvNoCC.mkDerivation {
  pname = "meta-rules-dat";
  version = "${builtins.substring 0 8 metaRulesSrc.lastModifiedDate}-${metaRulesSrc.shortRev}";
  src = metaRulesSrc;
  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 -t "$out/share/v2ray" "$src"/{geosite,geoip}.dat
    install -Dm644 -t "$out/share/GeoIP" "$src"/{country,GeoLite2-ASN}.mmdb
    runHook postInstall
  '';

  meta = {
    description = "MetaCubeX GeoSite, GeoIP, country and ASN databases";
    homepage = "https://github.com/MetaCubeX/meta-rules-dat";
    platforms = lib.platforms.all;
  };
}
