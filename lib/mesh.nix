{
  entry = {
    host = "racknerd";
    uris = [
      "tcp://198.44.31.116:11010"
      "udp://198.44.31.116:11010"
    ];
  };
  # Volunteer-run relays; they cannot read traffic encrypted with the network secret.
  publicPeers = [
    "tcp://easytier.weiai.org.cn:11010"
    "tcp://ros.scpsl.com.cn:11010"
    "tcp://183.230.36.171:11010"
  ];
  nodes = {
    racknerd = "10.144.144.1";
    cudy-tr3000 = "10.144.144.2";
    thinkpad-t14s = "10.144.144.3";
    lenovo-y7000p = "10.144.144.4";
    wsl2 = "10.144.144.5";
    redmi-turbo4 = "10.144.144.6";
    xiaomi-pad6-pro = "10.144.144.7";
    redmi-note10-pro = "10.144.144.8";
    azure = "10.144.144.9";
    rpi5 = "10.144.144.10";
  };
}
