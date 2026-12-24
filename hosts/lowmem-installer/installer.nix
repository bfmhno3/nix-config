# kexec installer for VMs with 1 GiB of RAM. The stock nixos-images initrd does not
# fit; this one carries only Hyper-V and KVM drivers and ext4/vfat.
{ nixos-images }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  kernelModules = [
    "hv_vmbus"
    "hv_storvsc"
    "hv_netvsc"
    "hv_utils"
    "hv_balloon"
    "virtio_pci"
    "virtio_net"
    "virtio_blk"
    "virtio_scsi"
    "ata_piix"
    "nvme"
    "sd_mod"
    "sr_mod"
    "ext4"
    "vfat"
    "nls_cp437"
    "nls_iso8859-1"
    "squashfs"
    "overlay"
    # The /etc overlay of the installer is an erofs image.
    "erofs"
    "loop"
    "af_packet"
    "efivarfs"
    "autofs4"
    "dm_mod"
  ];
  kernel = config.boot.kernelPackages.kernel;
  modules = pkgs.makeModulesClosure {
    rootModules = kernelModules ++ config.boot.kernelModules;
    kernel = kernel.modules;
    firmware = pkgs.emptyDirectory;
    allowMissing = true;
  };
in
{
  imports = [
    nixos-images.nixosModules.kexec-installer
    nixos-images.nixosModules.noninteractive
  ];
  # ZFS brings a full Python with it.
  disabledModules = [ "${nixos-images}/nix/zfs-minimal.nix" ];

  nixpkgs = {
    hostPlatform = "x86_64-linux";
    overlays = [
      (final: _: {
        # nixos-generate-config brings Perl and bcachefs; copy it into the running
        # installer when a new host needs a hardware configuration.
        nixos-install-tools = final.symlinkJoin {
          name = "nixos-install-tools-slim";
          paths = [
            final.nixos-install
            final.nixos-enter
          ];
        };
      })
    ];
  };

  system.kexec-installer.name = "nixos-kexec-installer-lowmem";
  system.tools = {
    nixos-generate-config.enable = false;
    nixos-rebuild.enable = false;
  };
  system.modulesTree = lib.mkForce [
    # The initrd shrinks this tree again and expects the index files.
    (pkgs.runCommand "vm-modules" { passthru = { inherit (kernel) version modDirVersion; }; } ''
      cp -r --no-preserve=mode ${modules} $out
      cp ${kernel.modules}/lib/modules/*/modules.{order,builtin*} $out/lib/modules/*/
    '')
  ];

  boot = {
    kernelPackages = lib.mkForce pkgs.linuxPackages;
    supportedFilesystems = lib.genAttrs [
      "bcachefs"
      "btrfs"
      "f2fs"
      "ntfs"
      "xfs"
      "zfs"
    ] (_: lib.mkOverride 10 false);
    initrd = {
      includeDefaultModules = false;
      availableKernelModules = lib.mkForce kernelModules;
      kernelModules = lib.mkForce [
        "erofs"
        "hv_vmbus"
        "hv_storvsc"
        "sd_mod"
        "loop"
        "overlay"
        "squashfs"
      ];
    };
    kernelParams = [ "panic=30" ];
  };

  hardware = {
    enableAllHardware = lib.mkForce false;
    enableRedistributableFirmware = lib.mkForce false;
    firmware = lib.mkForce [ ];
    wirelessRegulatoryDatabase = lib.mkForce false;
  };
  netboot.squashfsCompression = "xz -Xdict-size 100%";
  networking.firewall.enable = false;
  networking.wireless.enable = lib.mkForce false;
  networking.wireless.iwd.enable = lib.mkForce false;
}
