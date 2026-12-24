{ config, ... }:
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

  wsl = {
    enable = true;
    defaultUser = config.mySystem.core.base.username;
    docker-desktop.enable = true;
  };

  programs.nix-ld.enable = true;
}
