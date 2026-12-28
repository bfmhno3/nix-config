{ config, pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  documentation.man.enable = false;

  mySystem.core = {
    nix.enable = true;
    user.enable = true;
    locale.enable = true;
  };

  mySystem.network.easytier.enable = true;

  mySystem.network.relay = {
    enable = true;
    users = [ "bfmhno3" ];
  };

  boot.loader.grub.device = "/dev/vda";
  boot.tmp.cleanOnBoot = true;

  networking = {
    useDHCP = false;
    usePredictableInterfaceNames = false;
    nameservers = [
      "8.8.8.8"
      "8.8.4.4"
    ];
    defaultGateway = "198.44.31.65";
    interfaces.eth0 = {
      ipv4.addresses = [
        {
          address = "198.44.31.116";
          prefixLength = 26;
        }
      ];
      ipv4.routes = [
        {
          address = "198.44.31.65";
          prefixLength = 32;
        }
      ];
    };
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  users.users.${config.mySystem.core.base.username}.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDC6bsJluKQLGg2NcZH2H6bAje/LDo5vQ/o34/N0Isc7 858446559@qq.com"
  ];
  # The only login is an SSH key and the user has no password; remote deploys need sudo.
  security.sudo.wheelNeedsPassword = false;

  environment.systemPackages = [
    pkgs.dix
    pkgs.kitty.terminfo
  ];
}
