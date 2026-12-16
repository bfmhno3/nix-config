{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.sparkle;
  data = "${pkgs.meta-rules-dat}/share";
  files = {
    "geosite.dat" = "${data}/v2ray/geosite.dat";
    "geoip.dat" = "${data}/v2ray/geoip.dat";
    "country.mmdb" = "${data}/GeoIP/country.mmdb";
    "ASN.mmdb" = "${data}/GeoIP/GeoLite2-ASN.mmdb";
  };
in
{
  options.myHome.apps.sparkle.enable = lib.mkEnableOption "Nix-managed Sparkle geodata";

  config = lib.mkIf cfg.enable {
    # Sparkle only seeds missing databases, so existing profiles otherwise stay on old data.
    xdg.configFile = lib.mergeAttrsList (
      map
        (
          dir:
          lib.mapAttrs' (
            name: source:
            lib.nameValuePair "sparkle/${dir}/${name}" {
              inherit source;
              force = true;
            }
          ) files
        )
        [
          "work"
          "test"
        ]
    );
  };
}
