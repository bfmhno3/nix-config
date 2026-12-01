{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mySystem.dev.embedded;
  jlink = pkgs.unstable.segger-jlink;
  # fetchurl always resumes with --continue-at -, which curl rejects for the
  # POST that SEGGER requires to accept its license.
  jlinkSource = pkgs.stdenvNoCC.mkDerivation {
    inherit (jlink.src) name outputHash;
    outputHashMode = "flat";
    nativeBuildInputs = [
      pkgs.curl
      pkgs.cacert
    ];
    SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
    buildCommand = ''
      curl --fail --location --retry 3 --retry-all-errors --silent --show-error \
        --data accept_license_agreement=accepted \
        --output $out ${lib.escapeShellArg jlink.src.url}
    '';
  };
  jlinkPackage = (jlink.override { headless = true; }).overrideAttrs (_: {
    src = jlinkSource;
  });
in
{
  options.mySystem.dev.embedded = {
    enable = lib.mkEnableOption "embedded development tools";
  };
  config = lib.mkIf cfg.enable {
    nixpkgs.config.segger-jlink.acceptLicense = true;

    services.udev.packages = with pkgs; [
      openocd
      stlink
      probe-rs-tools
      jlinkPackage
      saleae-logic-2
    ];
    environment.systemPackages = with pkgs; [
      openocd
      stlink
      probe-rs-tools
      jlinkPackage
      saleae-logic-2
      unstable.kicad
      minicom
      picocom
    ];
  };
}
