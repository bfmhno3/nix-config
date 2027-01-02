{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mySystem.network.hotspot;
  # dae.nix names this interface in lan_interface. The p2p- prefix keeps NixOS's
  # udev rule from restarting wpa_supplicant, which would drop the station.
  ap = "p2p-ap0";
  runtimeInputs = [
    config.networking.networkmanager.package
    pkgs.coreutils
    pkgs.gawk
    pkgs.iptables
    pkgs.iw
  ];
  up = pkgs.writeShellApplication {
    name = "hotspot-up";
    inherit runtimeInputs;
    text = ''
      ap=${ap}
      sta=$(nmcli -t -f DEVICE,TYPE device | awk -F: -v ap="$ap" '$2 == "wifi" && $1 != ap && !found { print $1; found = 1 }')
      if [[ -z $sta ]]; then
        echo 'no Wi-Fi device' >&2
        exit 1
      fi

      # 5 GHz is no-IR under self-managed regulatory domains, so the access
      # point follows the station only on 2.4 GHz.
      freq=$(iw dev "$sta" link | awk '/freq:/ { print int($2) }')
      channel=6
      if [[ -n $freq ]] && ((freq < 3000)); then
        channel=$(iw dev "$sta" info | awk '$1 == "channel" { print $2 }')
      fi

      # Locally administered and always different from the station address.
      IFS=: read -r octet rest < "/sys/class/net/$sta/address"
      mac=$(printf '%02x:%s' $(((16#$octet | 2) ^ 4)) "$rest")
      iw dev "$sta" interface add "$ap" type __ap addr "$mac"

      for _ in {1..50}; do
        [[ $(nmcli -g GENERAL.STATE device show "$ap" 2>/dev/null) == 30* ]] && break
        sleep 0.1
      done
      nmcli device set "$ap" autoconnect no
      nmcli connection modify --temporary hotspot 802-11-wireless.channel "$channel"
      nmcli connection up hotspot ifname "$ap"

      # Docker sets the FORWARD policy to DROP.
      iptables -w -I FORWARD -i "$ap" -j ACCEPT
      iptables -w -I FORWARD -o "$ap" -j ACCEPT
    '';
  };
  down = pkgs.writeShellApplication {
    name = "hotspot-down";
    inherit runtimeInputs;
    # Also cleans up after a partial start, so every step may find nothing to do.
    text = ''
      ap=${ap}
      nmcli connection down hotspot || true
      iw dev "$ap" del || true
      iptables -w -D FORWARD -i "$ap" -j ACCEPT || true
      iptables -w -D FORWARD -o "$ap" -j ACCEPT || true
    '';
  };
in
{
  options.mySystem.network.hotspot = {
    enable = lib.mkEnableOption "a Wi-Fi hotspot that runs beside the station connection";
    ssid = lib.mkOption {
      type = lib.types.str;
      default = config.mySystem.core.base.hostName;
      defaultText = lib.literalExpression "config.mySystem.core.base.hostName";
      description = "Network name of the hotspot.";
    };
  };

  config = lib.mkIf cfg.enable {
    sops = {
      secrets.hotspot_psk.sopsFile = ../../secrets/hotspot.yaml;
      templates."hotspot.env" = {
        content = ''
          HOTSPOT_PSK=${config.sops.placeholder.hotspot_psk}
        '';
        restartUnits = [ "NetworkManager-ensure-profiles.service" ];
      };
    };

    networking = {
      networkmanager = {
        enable = true;
        ensureProfiles = {
          environmentFiles = [ config.sops.templates."hotspot.env".path ];
          profiles.hotspot = {
            connection = {
              id = "hotspot";
              type = "wifi";
              interface-name = ap;
              autoconnect = false;
            };
            wifi = {
              mode = "ap";
              band = "bg";
              channel = 6;
              inherit (cfg) ssid;
            };
            wifi-security = {
              key-mgmt = "wpa-psk";
              psk = "$HOTSPOT_PSK";
            };
            ipv4.method = "shared";
            ipv6.method = "disabled";
          };
        };
      };
      # DHCP and DNS of NetworkManager's shared mode.
      firewall.interfaces.${ap} = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [
          53
          67
        ];
      };
    };

    systemd.services.hotspot = {
      description = "Wi-Fi hotspot beside the station connection";
      requires = [ "NetworkManager.service" ];
      wants = [ "NetworkManager-ensure-profiles.service" ];
      after = [
        "NetworkManager.service"
        "NetworkManager-ensure-profiles.service"
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = lib.getExe up;
        ExecStopPost = lib.getExe down;
      };
    };

    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (action.id == "org.freedesktop.systemd1.manage-units" &&
            action.lookup("unit") == "hotspot.service" &&
            subject.isInGroup("wheel")) {
          return polkit.Result.YES;
        }
      });
    '';
  };
}
