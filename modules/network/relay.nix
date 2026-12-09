{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mySystem.network.relay;
  secret = name: { _secret = config.sops.secrets."relay_${name}".path; };
  stateDir = "/var/lib/sing-box";
  realityServer = "www.microsoft.com";
  realityTls = {
    enabled = true;
    server_name = realityServer;
    reality = {
      enabled = true;
      handshake = {
        server = realityServer;
        server_port = 443;
      };
      private_key = secret "reality_private_key";
      short_id = [ (secret "reality_short_id") ];
    };
  };
  vlessUsers = map (user: {
    name = user;
    uuid = secret "${user}_uuid";
    flow = "xtls-rprx-vision";
  }) cfg.users;
in
{
  options.mySystem.network.relay = {
    enable = lib.mkEnableOption "sing-box relay to the residential SOCKS5 exit";
    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      description = "Relay users; each needs relay_<user>_uuid and relay_<user>_hy2_password in secrets/relay.yaml.";
    };
  };

  config = lib.mkIf cfg.enable {
    sops.secrets =
      lib.genAttrs
        (map (name: "relay_${name}") (
          [
            "reality_private_key"
            "reality_short_id"
            "home_server"
            "home_username"
            "home_password"
          ]
          ++ lib.concatMap (user: [
            "${user}_uuid"
            "${user}_hy2_password"
          ]) cfg.users
        ))
        (_: {
          sopsFile = ../../secrets/relay.yaml;
          restartUnits = [ "sing-box.service" ];
        });

    services.sing-box = {
      enable = true;
      settings = {
        log.level = "warn";
        dns.servers = [
          {
            type = "local";
            tag = "local";
          }
        ];
        inbounds = [
          {
            type = "vless";
            tag = "reality-home";
            listen = "::";
            listen_port = 443;
            users = vlessUsers;
            tls = realityTls;
          }
          {
            type = "vless";
            tag = "reality-direct";
            listen = "::";
            listen_port = 2053;
            users = vlessUsers;
            tls = realityTls;
          }
          {
            type = "hysteria2";
            tag = "hy2-home";
            listen = "::";
            listen_port = 8443;
            users = map (user: {
              name = user;
              password = secret "${user}_hy2_password";
            }) cfg.users;
            tls = {
              enabled = true;
              alpn = [ "h3" ];
              certificate_path = "${stateDir}/hy2.crt";
              key_path = "${stateDir}/hy2.key";
            };
          }
        ];
        outbounds = [
          {
            type = "socks";
            tag = "home";
            version = "5";
            server = secret "home_server";
            server_port = 38862;
            username = secret "home_username";
            password = secret "home_password";
          }
          {
            type = "direct";
            tag = "direct";
          }
        ];
        route = {
          default_domain_resolver = "local";
          rules = [
            # Relay users must not reach the VPS's or the residential network's private ranges.
            {
              ip_is_private = true;
              action = "reject";
            }
            {
              inbound = [ "reality-direct" ];
              outbound = "direct";
            }
          ];
          final = "home";
        };
      };
    };

    systemd.services = {
      sing-box-hy2-cert = {
        description = "Generate the self-signed Hysteria2 certificate";
        serviceConfig = {
          Type = "oneshot";
          User = "sing-box";
          Group = "sing-box";
          StateDirectory = "sing-box";
          StateDirectoryMode = "0700";
          UMask = "0077";
          RemainAfterExit = true;
        };
        # Clients pin this certificate's SHA-256, so it is generated once and kept.
        script = ''
          if ! test -s ${stateDir}/hy2.key; then
            ${pkgs.openssl}/bin/openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
              -nodes -days 36500 -subj /CN=www.bing.com \
              -keyout ${stateDir}/hy2.key.tmp -out ${stateDir}/hy2.crt
            ${pkgs.coreutils}/bin/mv ${stateDir}/hy2.key.tmp ${stateDir}/hy2.key
          fi
        '';
      };

      sing-box = {
        requires = [ "sing-box-hy2-cert.service" ];
        after = [ "sing-box-hy2-cert.service" ];
      };
    };

    networking.firewall = {
      allowedTCPPorts = [
        443
        2053
      ];
      allowedUDPPorts = [ 8443 ];
    };

    boot.kernel.sysctl = {
      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";
      # quic-go (Hysteria2) warns and loses throughput with the default UDP buffers.
      "net.core.rmem_max" = 16777216;
      "net.core.wmem_max" = 16777216;
      # The 227 ms path to the client needs a larger send window than the 4 MiB default cap.
      "net.ipv4.tcp_rmem" = "4096 131072 16777216";
      "net.ipv4.tcp_wmem" = "4096 16384 16777216";
      # Some client networks drop full-size packets without an ICMP reply, which
      # stalls the SSH/TLS handshake. Mode 2 starts at base_mss and probes upward,
      # so every path settles on its own MTU.
      "net.ipv4.tcp_mtu_probing" = 2;
      # Relay connections idle between bursts; keep the congestion window.
      "net.ipv4.tcp_slow_start_after_idle" = 0;
    };
  };
}
