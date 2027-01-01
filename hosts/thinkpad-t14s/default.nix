{ config, ... }:
{
  imports = [ ./hardware-configuration.nix ];

  mySystem = {
    core = {
      grub = {
        enable = true;
        screen = "4k";
      };
      nix.enable = true;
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
    greetd = {
      fprintAuth = true;
      howdy.enable = true;
      # Password first, so a submitted password never triggers biometrics.
      # Biometrics run only when the password is empty or wrong.
      rules.auth.fprintd = {
        order = config.security.pam.services.greetd.rules.auth.login.order + 10;
        control = "sufficient";
        modulePath = "${config.services.fprintd.package}/lib/security/pam_fprintd.so";
        settings = {
          timeout = 5;
          "max-tries" = 1;
        };
      };
      rules.auth.howdy = {
        order = config.security.pam.services.greetd.rules.auth.login.order + 20;
        control = config.security.pam.howdy.control;
        modulePath = "${config.services.howdy.package}/lib/security/pam_howdy.so";
      };
    };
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
