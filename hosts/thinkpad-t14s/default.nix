{ config, pkgs, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  mySystem = {
    core = {
      grub = {
        enable = true;
        screen = "4k";
      };
      nix.enable = true;
      nix.axolotlCache.enable = true;
      nix.numtideCache.enable = true;
      user.enable = true;
      locale = {
        enable = true;
        timeZone = "America/Los_Angeles";
        extraLocale = "en_US.UTF-8";
      };
      network.enable = true;
    };
    desktop = {
      common.enable = true;
      fonts.enable = true;
      niri.enable = true;
      luciole.enable = true;
      greetd.enable = true;
      gaming.enable = true;
      sunshine.enable = true;
    };
    hardware = {
      bluetooth.enable = true;
      battery.enable = true;
    };
    network = {
      tools.enable = true;
      easytier.enable = true;
      sparkle.enable = false;
      searxng.enable = true;
      localsend.enable = true;
      hotspot.enable = true;
      dae = {
        enable = true;
        autoStart = true;
      };
      honk.enable = true;
    };
    dev = {
      general.enable = true;
      embedded.enable = true;
      stm32cubemx = {
        enable = true;
        uiScale = null;
      };
      android.enable = true;
      claudeDesktop.enable = true;
    };
  };

  boot.loader.efi.canTouchEfiVariables = true;
  # Builds and deploys rpi5.
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  users.users.${config.mySystem.core.base.username}.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDC6bsJluKQLGg2NcZH2H6bAje/LDo5vQ/o34/N0Isc7 858446559@qq.com"
    # wsl2
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOQlqJ1GSCmaVbPqRuP9bLZCJ8AHaIzLIoSUf+GfCrsx 858446559@qq.com"
  ];

  services.fprintd.enable = true;

  security.pam.services = {
    polkit-1 = {
      fprintAuth = false;
      howdy.enable = false;
    };
    # greetd and the Noctalia lock screen both authenticate through `login`.
    # A typed password must only be checked as a password; an empty one selects
    # face authentication, then fingerprint.
    login.rules.auth =
      let
        passwordOrder = config.security.pam.services.login.rules.auth.unix.order;
      in
      {
        typed-password = {
          order = passwordOrder + 10;
          control = "[success=die default=ignore]";
          modulePath = "${config.security.pam.package}/lib/security/pam_exec.so";
          args = [
            "quiet"
            "expose_authtok"
            "${pkgs.gnugrep}/bin/grep"
            "-qz"
            "."
          ];
        };
        howdy.order = passwordOrder + 20;
        fprintd = {
          order = passwordOrder + 30;
          settings = {
            timeout = 5;
            "max-tries" = 1;
          };
        };
      };
    # Face authentication needs no deliberate action, so sudo accepts only a
    # fingerprint touch or the password.
    sudo = {
      fprintAuth = true;
      howdy.enable = false;
      rules.auth.fprintd.settings = {
        timeout = 5;
        "max-tries" = 1;
      };
    };
  };

  services.howdy = {
    enable = true;
    control = "sufficient";
    settings = {
      core.detection_notice = true;
      video.device_path = "/dev/video2";
    };
  };

  services.linux-enable-ir-emitter = {
    enable = true;
    device = "video2";
  };

}
