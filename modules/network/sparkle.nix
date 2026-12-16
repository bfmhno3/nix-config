{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mySystem.network.sparkle;
  package = pkgs.unstable.sparkle;
in
{
  options.mySystem.network.sparkle.enable = lib.mkEnableOption "Sparkle (Another Mihomo GUI)";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ package ];
    boot.kernelModules = [ "tun" ];

    # Sparkle uses pkexec to pair the GUI's public key and UID with the service.
    security.polkit = {
      enable = true;
      enablePkexecWrapper = true;
    };

    systemd.services.SparkleService = {
      description = "Sparkle system service";
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ];
      serviceConfig = {
        ExecStart = "${package}/share/sparkle/resources/files/sparkle-service service run";
        Restart = "on-failure";
      };
    };

    # Proxied replies injected on the TUN device are dropped by strict reverse path
    # filtering (nixpkgs#477636); trustedInterfaces does not exempt rpfilter here.
    networking.firewall.checkReversePath = "loose";
  };
}
