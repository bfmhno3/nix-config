# Installing NixOS on a 1 GiB VM

The stock nixos-anywhere installer (about 450 MB of initrd) cannot be kexec'ed on a VM
with 1 GiB of RAM. `installer.nix` builds one of about 200 MB. It supports x86_64
Hyper-V (Azure) and KVM guests with an ext4 root and nothing else: no ZFS, btrfs, xfs
or hardware firmware.

Installing **erases the whole disk**. A kexec failure does not: reboot returns to the old
system.

## Prepare the running Linux

Add swap. If `/sys/kernel/debug/kho` exists (Ubuntu's 7.0 Azure kernel), also turn off
Kexec HandOver, which keeps about half of the RAM from the installer:

```sh
# GRUB based systems; reboot before adding swap
echo 'GRUB_CMDLINE_LINUX="$GRUB_CMDLINE_LINUX kho=off"' | sudo tee /etc/default/grub.d/99-kho.cfg
sudo update-grub && sudo reboot

sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile && sudo swapon /swapfile
```

## Build the installer

From the repository root:

```sh
nix build .#nixosConfigurations.lowmem-installer.config.system.build.kexecInstallerTarball -o result-installer
```

## Reinstall an existing host

The committed `hardware-configuration.nix` is reused:

```sh
nix run github:nix-community/nixos-anywhere -- --flake .#<host> --kexec result-installer/*.tar.gz \
  --build-on local --copy-host-keys -i <key> <user>@<ip>
```

`--copy-host-keys` keeps the SSH host key, which sops-nix uses to decrypt secrets.

## Install a new host

The host needs `disko.devices` and the `disko` module in `flake.nix` (see `hosts/azure`).

1. Enter the installer:

   ```sh
   nix run github:nix-community/nixos-anywhere -- --flake .#<host> --phases kexec \
     --kexec result-installer/*.tar.gz -i <key> <user>@<ip>
   ```

2. The installer has no `nixos-generate-config`; copy it in and run it:

   ```sh
   tool=$(nix build --no-link --print-out-paths --inputs-from . nixpkgs#nixos-install-tools)
   NIX_SSHOPTS="-i <key>" nix copy --no-check-sigs --substitute-on-destination --to ssh-ng://root@<ip> $tool
   ssh -i <key> root@<ip> "$tool/bin/nixos-generate-config --no-filesystems --show-hardware-config" \
     > hosts/<host>/hardware-configuration.nix
   git add hosts/<host>
   ```

3. Install:

   ```sh
   nix run github:nix-community/nixos-anywhere -- --flake .#<host> --phases disko,install,reboot \
     --build-on local --copy-host-keys -i <key> root@<ip>
   ```

## If the installer does not come back

Boot it locally in QEMU before retrying. `kexec/run` appends a cpio archive with `ssh/`
(host keys, `authorized_keys`) and `addrs.json`, `routes-v4.json`, `routes-v6.json` to the
initrd; without it the initrd stops in emergency mode.
