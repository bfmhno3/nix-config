{ config, lib, ... }:
let
  cfg = config.mySystem.core.nix;
  username = config.mySystem.core.base.username;
in
{
  options.mySystem.core.nix = {
    enable = lib.mkEnableOption "Nix configuration";
    numtideCache.enable = lib.mkEnableOption "the Numtide binary cache";
  };

  config = lib.mkIf cfg.enable {
    nix = {
      settings = {
        trusted-users = [ username ];
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        substituters = [
          "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
          "https://mirrors.ustc.edu.cn/nix-channels/store"
          "https://cache.nixos.org"
        ];
        extra-substituters = [
          "https://nix-community.cachix.org"
        ]
        ++ lib.optional cfg.numtideCache.enable "https://cache.numtide.com";
        extra-trusted-public-keys = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        ]
        ++ lib.optional cfg.numtideCache.enable "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";
        builders-use-substitutes = true;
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
