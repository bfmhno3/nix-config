{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  options.mySystem.network.honk.enable = lib.mkEnableOption "honk";

  config = lib.mkIf config.mySystem.network.honk.enable {
    environment.systemPackages = [
      inputs.daeuniverse.packages.${pkgs.stdenv.hostPlatform.system}.honk-unstable
    ];
  };
}
