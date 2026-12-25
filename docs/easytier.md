# EasyTier mesh

All devices share one virtual LAN. NixOS hosts are configured by this repository
(`mySystem.network.easytier`, topology in `lib/mesh.nix`); the router, Windows and
Android use the static configs below.

## Addresses

| Node | Address | Name | Managed by |
| --- | --- | --- | --- |
| RackNerd VPS (entry and relay) | `10.144.144.1` | `racknerd.mesh` | NixOS |
| Cudy TR3000 router (proxies `192.168.1.0/24`) | `10.144.144.2` | `cudy-tr3000.mesh` | this document |
| ThinkPad T14s | `10.144.144.3` | `thinkpad-t14s.mesh` | NixOS |
| Lenovo Y7000P (Windows 11) | `10.144.144.4` | `lenovo-y7000p.mesh` | this document |
| NixOS on WSL2 | `10.144.144.5` | `wsl2.mesh` | NixOS |
| Redmi Turbo 4 (Android) | `10.144.144.6` | `redmi-turbo4.mesh` | this document |
| Xiaomi Pad 6 Pro (Android) | `10.144.144.7` | `xiaomi-pad6-pro.mesh` | this document |
| Redmi Note 10 Pro (Android) | `10.144.144.8` | `redmi-note10-pro.mesh` | this document |
| Azure VM | `10.144.144.9` | `azure.mesh` | NixOS |
| Raspberry Pi 5 | `10.144.144.10` | `rpi5.mesh` | NixOS |

The network secret is never written into this repository in plain text. Read it with:

```sh
nix shell nixpkgs#sops -c sops decrypt --extract '["easytier_network_secret"]' secrets/easytier.yaml
```

Replace `<SECRET>` in the configs with that value.

## Base config

Used by the router as is:

```toml
instance_name = "mesh"
hostname = "cudy-tr3000"
ipv4 = "10.144.144.2/24"
listeners = ["tcp://0.0.0.0:11010", "udp://0.0.0.0:11010"]

[network_identity]
network_name = "bfmhno3-mesh"
network_secret = "<SECRET>"

[[peer]]
uri = "tcp://198.44.31.116:11010"

[[peer]]
uri = "udp://198.44.31.116:11010"

[[peer]]
uri = "tcp://easytier.weiai.org.cn:11010"

[[peer]]
uri = "tcp://ros.scpsl.com.cn:11010"

[[peer]]
uri = "tcp://183.230.36.171:11010"

[[proxy_network]]
cidr = "192.168.1.0/24"

[flags]
dev_name = "et0"
latency_first = true
private_mode = true
```

Differences per device; none has a `[[proxy_network]]` section:

| Device | hostname | ipv4 | listeners |
| --- | --- | --- | --- |
| Lenovo Y7000P | `lenovo-y7000p` | `10.144.144.4/24` | ports `11020` instead of `11010`, because WSL2 forwards its own 11010 to Windows localhost |
| Redmi Turbo 4 | `redmi-turbo4` | `10.144.144.6/24` | `listeners = []`, and omit `dev_name` |
| Xiaomi Pad 6 Pro | `xiaomi-pad6-pro` | `10.144.144.7/24` | `listeners = []`, and omit `dev_name` |
| Redmi Note 10 Pro | `redmi-note10-pro` | `10.144.144.8/24` | `listeners = []`, and omit `dev_name` |

## Router (ImmortalWrt 25.12.1, aarch64_cortex-a53)

1. Download `EasyTier-v2.6.4-aarch64_cortex-a53-SNAPSHOT.zip` from the
   [`EasyTier/luci-app-easytier` v2.6.4 release](https://github.com/EasyTier/luci-app-easytier/releases/tag/v2.6.4)
   (`SNAPSHOT` holds apk packages, `22.03.7` holds ipk). Copy
   `easytier-noweb-2.6.4.apk`, `luci-app-easytier-2.6.4-r1.apk` and the
   `luci-i18n-easytier-zh-cn` apk to `/tmp`.
2. Install:

   ```sh
   apk update && apk add --allow-untrusted kmod-tun /tmp/easytier-noweb-2.6.4.apk /tmp/luci-app-easytier-2.6.4-r1.apk /tmp/luci-i18n-easytier-zh-cn-*.apk
   ```

3. Save the base config as `/etc/easytier/config.toml`, `chmod 600` it, then:

   ```sh
   uci set easytier.@easytier[0].etcmd='config'
   uci set easytier.@easytier[0].et_forward='etfwlan lanfwet'
   uci set easytier.@easytier[0].log='info'
   uci set easytier.@easytier[0].enabled='1'
   uci commit easytier
   /etc/init.d/easytier restart
   ```

   The init script opens port 11010 on WAN and creates the `EasyTier` firewall
   zone. `lanfwet` lets LAN devices without EasyTier reach the mesh.

4. Put these at the top of the `routing` block in the router's dae config, then
   reload dae. honk is expected to accept the same rules (unverified: run its own
   config validation first).

   ```
   pname(easytier-core) -> direct
   dip(198.44.31.116) -> direct
   sport(11010, 11020) -> direct
   dport(11010) -> direct
   ```

If the 2.6.4 core misbehaves with 2.7.x peers, upload
`easytier-linux-aarch64-v2.7.2.zip` on the LuCI upload page; the same config is valid.

## Windows 11

Use an administrator PowerShell.

1. Save the Windows variant of the config as `C:\EasyTier\config.toml`.
2. In `C:\EasyTier`, run the installer, choose the config file above when asked.
   It installs an autostart service.

   ```powershell
   iwr "https://raw.githubusercontent.com/EasyTier/EasyTier/v2.7.2/script/install.cmd" -OutFile install.cmd; .\install.cmd -ConfigType File
   ```

3. Allow the mesh in:

   ```powershell
   New-NetFirewallRule -DisplayName "EasyTier mesh" -Direction Inbound -RemoteAddress 10.144.144.0/24 -Action Allow -Protocol Any
   ```

4. Append these lines to `C:\Windows\System32\drivers\etc\hosts`, then run
   `wsl --shutdown` so WSL picks them up:

   ```
   10.144.144.1  racknerd.mesh
   10.144.144.2  cudy-tr3000.mesh
   10.144.144.3  thinkpad-t14s.mesh
   10.144.144.4  lenovo-y7000p.mesh
   10.144.144.5  wsl2.mesh
   10.144.144.6  redmi-turbo4.mesh
   10.144.144.7  xiaomi-pad6-pro.mesh
   10.144.144.8  redmi-note10-pro.mesh
   10.144.144.9  azure.mesh
   10.144.144.10 rpi5.mesh
   ```

5. Clash Verge Rev, used away from home: add this as the global extend script. If
   the runtime config does not show `route-exclude-address`, set the two ranges in
   the TUN settings dialog instead.

   ```js
   function main(config) {
     const mesh = ["10.144.144.0/24", "192.168.1.0/24"];
     config.tun = config.tun || {};
     config.tun["route-exclude-address"] = [...(config.tun["route-exclude-address"] || []), ...mesh];
     config.rules = [
       "PROCESS-NAME,easytier-core.exe,DIRECT",
       "PROCESS-NAME,easytier-core,DIRECT",
       ...mesh.map((cidr) => `IP-CIDR,${cidr},DIRECT,no-resolve`),
       ...(config.rules || []),
     ];
     return config;
   }
   ```

## Android

On each phone and tablet, install `app-arm64-release.apk` from the
[EasyTier v2.7.2 release](https://github.com/EasyTier/EasyTier/releases/tag/v2.7.2),
create a network, open "Edit config file", paste that device's variant of the
config, start it, accept the VPN prompt, and exempt the app from battery
optimisation.

Limits:

- Android runs one VPN at a time, so EasyTier and a proxy app cannot both be on.
- `.mesh` names do not resolve there; use addresses.

## Public nodes

Backup relays, run by volunteers:

- `tcp://easytier.weiai.org.cn:11010`
- `tcp://ros.scpsl.com.cn:11010` (limited to 10 Mbps)
- `tcp://183.230.36.171:11010`

Replacements can be found on the
[uptime monitor](https://ruixuan.online/uptime/easytier). Operators see public
IPs, the network name and traffic volume, but not content. Nodes can vanish at any
time. Do not use `bulk-import` entries from other lists: they look like scan
results, not nodes offered by their owners. When a node dies, change
`lib/mesh.nix` and each static config.

## Address clashes

- `10.144.144.0/24` is chosen to avoid the campus `10.115.0.0/16` and Docker's
  `172.17.0.0/16`. If a joined network uses it, change the prefix in
  `lib/mesh.nix` and in the static configs.
- On a foreign Wi-Fi that also uses `192.168.1.0/24`, the local network wins and
  the home LAN is unreachable; mesh addresses still work. To avoid this, change
  the router's LAN range, `[[proxy_network]]` and the Clash script together.
