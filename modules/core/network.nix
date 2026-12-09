{ config, lib, ... }:
let
  cfg = config.mySystem.core.network;
in
{
  options.mySystem.core.network.enable = lib.mkEnableOption "core networking";

  config = lib.mkIf cfg.enable {
    networking.networkmanager.enable = true;

    boot.kernel.sysctl = {
      # Campus and mobile paths filter ICMP frag-needed while running below 1500
      # MTU; without probing, full-size retransmissions black-hole until RTO.
      "net.ipv4.tcp_mtu_probing" = 1;
      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";
      # quic-go (Hysteria2) warns and loses throughput with the default UDP buffers.
      "net.core.rmem_max" = 16777216;
      "net.core.wmem_max" = 16777216;
      "net.ipv4.tcp_wmem" = "4096 16384 16777216";
    };

    services.openssh = {
      enable = true;
      settings = {
        X11Forwarding = true;
        PermitRootLogin = "no";
        PasswordAuthentication = false;
      };
      openFirewall = true;
    };
  };
}
