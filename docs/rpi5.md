# Raspberry Pi 5 (`rpi5`)

Robot computer for [wheeltec-r550-ros2](https://github.com/bfmhno3/wheeltec-r550-ros2).

| Item | Value |
| --- | --- |
| Hardware | Raspberry Pi 5B 8GB, microSD only |
| System | `nixos-26.11`, `nixos-hardware` `raspberry-pi-5` profile and vendor kernel |
| Source | `hosts/rpi5` |
| Login | `ssh bfmhno3@rpi5.mesh`, keys of `thinkpad-t14s` and `wsl2` only, passwordless sudo |
| Network | Wi-Fi from `secrets/wifi.yaml`, Ethernet DHCP as fallback, [EasyTier](easytier.md) `10.144.144.10` |
| Devices | `/dev/r550_controller`, `/dev/r550_lidar`, `/dev/r550_camera` |
| Build hosts | `thinkpad-t14s` or `wsl2` |

## Kernel

`cache.nixos.org` does not have the vendor kernel, so the build host cross-compiles it
after every kernel update. This took about 70 minutes on the ThinkPad. The Pi cannot
rebuild after a kernel update, so always deploy from a build host.

To give the other build host an already built kernel:

```sh
nix copy --to ssh://joe@wsl2.mesh $(nix path-info '.#nixosConfigurations.rpi5.config.boot.kernelPackages.kernel^*')
```

## Prepare a build host

1. Activate its configuration for aarch64 emulation:

   ```sh
   nh os switch .#thinkpad-t14s   # or .#wsl2
   ```

2. On `wsl2` only:
   - Add `10.144.144.10 rpi5.mesh` to the Windows hosts file (through SwitchHosts).
   - Raise the limits in `C:\Users\<you>\.wslconfig`, then run `wsl --shutdown`:

     ```ini
     [wsl2]
     processors=14
     memory=40GB
     swap=16GB
     ```

## Keys

The Pi's SSH host key is created before the first boot, because sops-nix needs it to
decrypt the Wi-Fi password. It lives in `~/.local/share/rpi5/` on the ThinkPad and must
never enter the repository or the Nix store. Its public fingerprint is
`SHA256:BF8Gewu8FI0os8u6Ru14tm1nfgLC5BVteIWnZHHbQwI`.

Flashing needs this host key and editing secrets needs `~/.config/sops/age/keys.txt`.
To do either on `wsl2`, run on the ThinkPad:

```sh
ssh joe@wsl2.mesh 'install -d -m 700 ~/.local/share/rpi5 ~/.config/sops/age'
scp -p ~/.local/share/rpi5/ssh_host_ed25519_key{,.pub} joe@wsl2.mesh:.local/share/rpi5/
scp -p ~/.config/sops/age/keys.txt joe@wsl2.mesh:.config/sops/age/
```

## First install

1. Set the Wi-Fi SSID and password, then commit the file:

   ```sh
   nix shell --inputs-from . nixpkgs#sops -c sops secrets/wifi.yaml
   ```

2. Build the image:

   ```sh
   nix build .#nixosConfigurations.rpi5.config.system.build.sdImage -o result-rpi5
   ```

3. On `wsl2` only, attach a USB card reader (a built-in SD slot does not work this way).
   In PowerShell, with `bind` as administrator:

   ```powershell
   usbipd list
   usbipd bind --busid <id>
   usbipd attach --wsl --busid <id>
   ```

   Then run `sudo modprobe usb-storage` in WSL.

4. Flash. `<disk>` is the whole card from `lsblk -o NAME,SIZE,TRAN,MODEL`. **It is
   erased.** On `wsl2`, `/dev/sdX` also names WSL's own disks, so match the size.

   ```sh
   sudo dd if=$(echo result-rpi5/sd-image/*.img) of=/dev/<disk> bs=4M conv=fsync status=progress
   sudo blockdev --rereadpt /dev/<disk>
   mkdir -p /tmp/sd && sudo mount /dev/disk/by-label/NIXOS_SD /tmp/sd
   sudo install -D -m 600 ~/.local/share/rpi5/ssh_host_ed25519_key /tmp/sd/etc/ssh/ssh_host_ed25519_key
   sudo install -D -m 644 ~/.local/share/rpi5/ssh_host_ed25519_key.pub /tmp/sd/etc/ssh/ssh_host_ed25519_key.pub
   sudo umount /tmp/sd
   ```

5. Boot the Pi and run `ssh bfmhno3@rpi5.mesh` once from each build host. Compare the
   fingerprint with the one above.

## Deploy

```sh
nix develop -c just hosts deploy-rpi5
```

The output must include `rpi-firmware: done (/boot/firmware)`.

## Check the system

| Command | Expected |
| --- | --- |
| `uname -r` | `6.18.65` until the kernel is updated |
| `getconf PAGESIZE` | `16384` |
| `findmnt /boot/firmware` | the vfat partition |
| `df -h /` | the whole card |
| `nmcli -t -f NAME,DEVICE connection show --active` | includes `wifi:wlan0` |
| `ping -c1 racknerd.mesh` | succeeds |
| `systemctl --failed` | nothing |
| `ls -l /dev/r550_*` | three symlinks, with the robot connected |

After the first deploy, reboot and check that the Pi comes back.

## ROS

```sh
git clone https://github.com/bfmhno3/wheeltec-r550-ros2 && cd wheeltec-r550-ros2
nix build --dry-run --accept-flake-config .#devShells.aarch64-linux.default
```

If the dry run lists ROS packages to build, build them first:

```sh
nix build --accept-flake-config --max-jobs 1 --cores 4 --no-link .#devShells.aarch64-linux.default
```

Then:

```sh
direnv allow && just build && just test
```

**Lift the wheels off the ground**, then run `just router` and `just robot` in two
terminals. `ros2 topic hz /odom` and `ros2 topic hz /camera/image_raw` must report
steady rates.

## Troubleshooting

- **Not on the mesh:** connect Ethernet, find the address in the router and run
  `journalctl -u NetworkManager-ensure-profiles -u easytier-mesh`.
- **WPA3-only Wi-Fi:** set `key-mgmt = "sae"` in `hosts/rpi5/default.nix`.
- **USB devices drop out or over-current is logged:** the supply is probably not
  5 V / 5 A USB-PD. Only if it can deliver 5 A, set
  `hardware.raspberry-pi.configtxt.settings.pi5.usb_max_current_enable = true`.
