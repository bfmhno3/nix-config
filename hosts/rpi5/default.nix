{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  # No binary cache has this kernel; cross-compiling avoids building it under emulation.
  crossPkgs = import inputs.nixpkgs {
    localSystem = "x86_64-linux";
    crossSystem = "aarch64-linux";
  };
in
{
  mySystem.core = {
    nix.enable = true;
    user.enable = true;
    locale = {
      enable = true;
      timeZone = "America/Los_Angeles";
      extraLocale = "en_US.UTF-8";
    };
    network.enable = true;
  };

  mySystem.network.easytier.enable = true;

  boot = {
    kernelPackages = crossPkgs.linuxPackagesFor (
      crossPkgs.callPackage "${inputs.nixos-hardware}/raspberry-pi/common/kernel.nix" { rpiVersion = 5; }
    );
    # The TPM initrd support needs a module that requires ACPI.
    initrd.systemd.tpm2.enable = false;
    tmp.cleanOnBoot = true;
  };

  hardware = {
    # The SD image module enables modules for every board, which the vendor kernel lacks.
    enableAllHardware = lib.mkForce false;
    raspberry-pi.firmware = {
      enable = true;
      uboot.enable = true;
    };
  };
  # The firmware update on activation only runs while the partition is mounted.
  fileSystems."/boot/firmware".options = lib.mkForce [ "nofail" ];

  sdImage = {
    # The default 30 MiB leaves no room to replace files during an update.
    firmwareSize = 256;
    compressImage = false;
    populateRootCommands = ''
      mkdir -p ./files/boot
      ${config.boot.loader.generic-extlinux-compatible.populateCmd} -c ${config.system.build.toplevel} -d ./files/boot
    '';
  };

  sops = {
    secrets = {
      wifi_ssid.sopsFile = ../../secrets/wifi.yaml;
      wifi_psk.sopsFile = ../../secrets/wifi.yaml;
    };
    templates."wifi.env" = {
      content = ''
        WIFI_SSID='${config.sops.placeholder.wifi_ssid}'
        WIFI_PSK='${config.sops.placeholder.wifi_psk}'
      '';
      restartUnits = [ "NetworkManager-ensure-profiles.service" ];
    };
  };

  networking = {
    networkmanager.ensureProfiles = {
      environmentFiles = [ config.sops.templates."wifi.env".path ];
      profiles.wifi = {
        connection = {
          id = "wifi";
          type = "wifi";
        };
        wifi.ssid = "$WIFI_SSID";
        wifi-security = {
          key-mgmt = "wpa-psk";
          psk = "$WIFI_PSK";
        };
      };
    };
    # ModemManager probes serial ports, which would write to the motor controller.
    modemmanager.enable = false;
    # Zenoh router
    firewall.allowedTCPPorts = [ 7447 ];
  };

  services.udev.extraRules = builtins.readFile "${inputs.r550-ros2}/src/r550_bringup/udev/99-r550.rules";

  users.users.${config.mySystem.core.base.username} = {
    # Camera access; dialout for the serial ports comes from the user module.
    extraGroups = [ "video" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDC6bsJluKQLGg2NcZH2H6bAje/LDo5vQ/o34/N0Isc7 858446559@qq.com"
      # wsl2
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOQlqJ1GSCmaVbPqRuP9bLZCJ8AHaIzLIoSUf+GfCrsx 858446559@qq.com"
    ];
  };
  # The only login is an SSH key and the user has no password; remote deploys need sudo.
  security.sudo.wheelNeedsPassword = false;

  environment.systemPackages = [
    pkgs.dix
    pkgs.kitty.terminfo
  ];
}
