{ config, lib, ... }:
let
  cfg = config.mySystem.network.tuning;
in
{
  options.mySystem.network.tuning.enable =
    lib.mkEnableOption "TCP and UDP tuning for long-haul servers";

  config = lib.mkIf cfg.enable {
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
      # Connections idle between bursts; keep the congestion window.
      "net.ipv4.tcp_slow_start_after_idle" = 0;
    };
  };
}
