{
  config,
  lib,
  pkgs,
  myLib,
  ...
}:
let
  inherit (myLib) mesh;
  inherit (config.mySystem.core.base) hostName;
  cfg = config.mySystem.network.easytier;
  interface = "et0";
in
{
  options.mySystem.network.easytier.enable = lib.mkEnableOption "the EasyTier mesh network";

  config = lib.mkIf cfg.enable {
    sops = {
      secrets.easytier_network_secret.sopsFile = ../../secrets/easytier.yaml;
      templates."easytier.env" = {
        content = ''
          ET_NETWORK_SECRET=${config.sops.placeholder.easytier_network_secret}
        '';
        restartUnits = [ "easytier-mesh.service" ];
      };
    };

    services.easytier = {
      enable = true;
      package = pkgs.unstable.easytier;
      instances.mesh = {
        environmentFiles = [ config.sops.templates."easytier.env".path ];
        settings = {
          hostname = hostName;
          network_name = "bfmhno3-mesh";
          ipv4 = "${mesh.nodes.${hostName}}/24";
          peers = lib.optionals (hostName != mesh.entry.host) mesh.entry.uris ++ mesh.publicPeers;
        };
        extraSettings.flags = {
          dev_name = interface;
          latency_first = true;
          # Without this, any stranger's network could relay through these hosts.
          private_mode = true;
        };
      };
    };

    networking = {
      hosts = lib.mapAttrs' (name: address: lib.nameValuePair address [ "${name}.mesh" ]) mesh.nodes;
      firewall = {
        allowedTCPPorts = [ 11010 ];
        allowedUDPPorts = [ 11010 ];
        trustedInterfaces = [ interface ];
      };
    };
  };
}
