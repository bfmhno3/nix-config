{ config, lib, ... }:
let
  inherit (config.mySystem) desktop network;
  cfg = config.mySystem.core.nix;
  caches = lib.filter (cache: cache.enable) [
    {
      enable = cfg.enable;
      url = "https://nix-community.cachix.org";
      key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
    }
    {
      enable = cfg.enable && cfg.numtideCache.enable;
      url = "https://cache.numtide.com";
      key = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";
    }
    {
      enable = cfg.enable && cfg.axolotlCache.enable;
      url = "https://axlmc.cachix.org";
      key = "axlmc.cachix.org-1:dmsRJqFQqLMfvRveerHV3DxDCW1wq1N+TX1+dryYWZU=";
    }
    {
      enable = network.dae.enable || network.honk.enable;
      url = "https://daeuniverse.cachix.org";
      key = "daeuniverse.cachix.org-1:wjGntgPhhgfNtLykCJ+RWxcJ6uvM4gFd4nhuelo8C54=";
    }
    {
      enable = desktop.luciole.enable;
      url = "https://noctalia.cachix.org";
      key = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";
    }
  ];
in
{
  options.mySystem.core.nix = {
    axolotlCache.enable = lib.mkEnableOption "the Axolotl Launcher binary cache";
    numtideCache.enable = lib.mkEnableOption "the Numtide binary cache";
  };

  config.nix.settings = {
    substituters = lib.mkIf cfg.enable [
      "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
      "https://mirrors.ustc.edu.cn/nix-channels/store"
      "https://cache.nixos.org"
    ];
    extra-substituters = map (cache: cache.url) caches;
    extra-trusted-public-keys = map (cache: cache.key) caches;
    builders-use-substitutes = lib.mkIf cfg.enable true;
  };
}
