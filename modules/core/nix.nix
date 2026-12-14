{ config, lib, ... }:
let
  cfg = config.mySystem.core.nix;
  username = config.mySystem.core.base.username;
in
{
  options.mySystem.core.nix.enable = lib.mkEnableOption "Nix configuration";

  config = lib.mkIf cfg.enable {
    nix = {
      settings = {
        trusted-users = [ username ];
        experimental-features = [
          "nix-command"
          "flakes"
        ];
      };
      optimise.automatic = true;
    };

    programs.nh = {
      enable = true;
      flake = "/home/${username}/.config/nix-config";
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep-since 7d --keep 5";
      };
    };

    nixpkgs.config = {
      allowUnfree = true;
      # Zotero is built on this Firefox ESR runtime, which nixpkgs marks insecure.
      permittedInsecurePackages = [ "firefox-esr-140-bin-unwrapped-140.17.0esr" ];
      # GIMP and fcitx5-gtk still use GTK2; nixpkgs marks it broken ahead of
      # its removal in 27.05.
      problems.handlers."gtk+".broken = "warn";
    };
  };
}
