{ config, pkgs, ... }:
{
  mySystem.core = {
    nix.enable = true;
    nix.numtideCache.enable = true;
    user.enable = true;
    locale.enable = true;
  };

  mySystem.network = {
    searxng.enable = true;
    easytier.enable = true;
  };
  sops.age.keyFile = "/var/lib/sops-nix/key.txt";

  # Builds and deploys rpi5.
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  wsl = {
    enable = true;
    defaultUser = config.mySystem.core.base.username;
    docker-desktop.enable = true;
    # Any binfmt registration drops the Windows handler unless it is registered again.
    interop.register = true;
  };

  programs.nix-ld.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  users.users.${config.mySystem.core.base.username}.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDC6bsJluKQLGg2NcZH2H6bAje/LDo5vQ/o34/N0Isc7 858446559@qq.com"
  ];

  environment.systemPackages = [ pkgs.kitty.terminfo ];
}
