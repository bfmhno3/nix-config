{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mySystem.network.staticSite;
  root = "/var/www/site";
  user = "site-deploy";
in
{
  options.mySystem.network.staticSite = {
    enable = lib.mkEnableOption "static website on port 80, published over rsync";
    deployKeys = lib.mkOption {
      type = lib.types.listOf lib.types.singleLineStr;
      default = [ ];
      description = "SSH public keys that may only write into the site directory.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.caddy = {
      enable = true;
      virtualHosts.":80".extraConfig = ''
        root * ${root}
        encode zstd gzip
        file_server
        handle_errors {
          rewrite * /404.html
          file_server
        }
      '';
    };
    networking.firewall.allowedTCPPorts = [ 80 ];

    users.groups.${user} = { };
    users.users.${user} = {
      isSystemUser = true;
      group = user;
      # sshd runs the forced command through the login shell.
      shell = pkgs.bashInteractive;
      openssh.authorizedKeys.keys = map (
        key: ''restrict,command="${lib.getExe pkgs.rrsync} -wo ${root}" ${key}''
      ) cfg.deployKeys;
    };

    systemd.tmpfiles.rules = [ "d ${root} 0755 ${user} ${user} -" ];
  };
}
