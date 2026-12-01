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
        substituters = [
          "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
          "https://mirrors.ustc.edu.cn/nix-channels/store"
          "https://cache.nixos.org"
        ];
        extra-substituters = [ "https://nix-community.cachix.org" ];
        extra-trusted-public-keys = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        ];
        builders-use-substitutes = true;
      };
      gc = {
        automatic = lib.mkDefault true;
        dates = lib.mkDefault "weekly";
        options = lib.mkDefault "--delete-older-than 7d";
      };
      optimise.automatic = true;
    };

    nixpkgs.config = {
      allowUnfree = true;
      # nixpkgs merges this list by replacement, so every entry lives here.
      # - Zotero 10.0.9 bundles Firefox ESR 140, which nixpkgs flags as EOL
      #   since 2026-10-13. Upstream still ships it and no newer package exists.
      # - CLion 2026.2 is flagged for CVE-2026-111497 while upstream 2026.3
      #   cannot be packaged; its bundled .NET runtime is past the fix.
      permittedInsecurePackages = [
        "clion-2026.2.4.1"
        "firefox-esr-140-bin-unwrapped-140.17.0esr"
      ];
      # GIMP and fcitx5-gtk still use GTK2; nixpkgs marks it broken ahead of
      # its removal in 27.05.
      problems.handlers."gtk+".broken = "warn";
    };
  };
}
