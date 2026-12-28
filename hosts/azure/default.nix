{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ./hardware-configuration.nix ];

  documentation.man.enable = false;

  mySystem.core = {
    nix.enable = true;
    user.enable = true;
    locale.enable = true;
  };

  mySystem.network = {
    tuning.enable = true;
    easytier.enable = true;
    staticSite = {
      enable = true;
      # Held by the deploy workflow of the bfmhno3/site repository.
      deployKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM+yrYPAEy/pUG+ptsAmqNDvZbfvLYoVtMt1u+7hHuQ/ site-deploy@github-actions"
      ];
    };
  };

  # The China mirrors are slow from Japan.
  nix.settings.substituters = lib.mkForce [ "https://cache.nixos.org" ];

  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/sda";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "512M";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        swap = {
          size = "2G";
          content.type = "swap";
        };
        root = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };

  boot = {
    loader.grub = {
      enable = true;
      efiSupport = true;
      efiInstallAsRemovable = true;
      device = "nodev";
      # The Azure serial console is the only way in when the network is down.
      extraConfig = ''
        serial --unit=0 --speed=115200
        terminal_input serial console
        terminal_output serial console
      '';
    };
    kernelParams = [
      "console=tty1"
      "console=ttyS0,115200"
    ];
    tmp.cleanOnBoot = true;
  };

  # The private address and routes come from Azure DHCP.
  networking.usePredictableInterfaceNames = false;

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
    # Azure-managed key pair.
    "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCqtrsxvWPEBIHazb9y3kNxdu4JUgfwwbTu3MyfL93lbBoizx6xE8tIutYdEnNkdKJKQICS5r35xWDz2zzcisp7b5g5eDImM+5bDEv9MC4bbdJq/fTTha8NuL7uo65SqMRwC7HBgzd6QpGoevBFhov0Vbuw0Y+/vyc2ACYuGlLmlKoxlI0HKlg1aekhyH2wBn6oixWolWmTAI71T4DtMgkoVg2nTj5TBCYwfUWzjup6lVNBaS4qO/LzhBrSdb5PKy+bh0Wl0mDbnZirOP+JJuJqGi9Tu7kLWVBaegW27ffijJzxpMlLIHmcsELjrn2GFvzfHzL/vkCcTlGeYn6+jljBYrfoESo2Tybh4cZxufgSTHFmipqrXQ/XPnzhn1L9AWIKxIOm2SlC+ZIRv7y3kqOfQZdRqr1gH5HiO5EPT9wJJxQu3iqqdrI54qqDEjtYJI78hoSfrST6X+yzOPnKWaa1OlaXwEydSB1vXDql/fAUlAqFra+tRAyUlqVd/ktK4K0="
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDC6bsJluKQLGg2NcZH2H6bAje/LDo5vQ/o34/N0Isc7 858446559@qq.com"
  ];
  # The only login is an SSH key and the user has no password; remote deploys need sudo.
  security.sudo.wheelNeedsPassword = false;

  environment.systemPackages = [
    pkgs.dix
    pkgs.kitty.terminfo
  ];
}
