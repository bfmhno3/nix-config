{
  description = "Modular NixOS and Home Manager configuration";

  inputs = {
    # Keep upstream's nixpkgs pin to match its Cachix builds; Cachix covers release tags.
    axolotl-launcher.url = "git+https://github.com/Axolotl-Launcher/Axolotl?ref=refs/tags/v1.11.6&shallow=1";
    # Keep upstream's nixpkgs pin to match its Cachix builds.
    daeuniverse.url = "github:daeuniverse/flake.nix";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
    meta-rules-dat = {
      url = "github:MetaCubeX/meta-rules-dat/release";
      flake = false;
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    oh-my-tmux = {
      url = "github:gpakosz/.tmux";
      flake = false;
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-images = {
      url = "github:nix-community/nixos-images";
      inputs.nixos-stable.follows = "nixpkgs";
      inputs.nixos-unstable.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    r550-ros2 = {
      url = "github:bfmhno3/wheeltec-r550-ros2";
      flake = false;
    };
    luciole.url = "github:noctalia-dev/luciole/cachix";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      llm-agents,
      ...
    }:
    let
      defaultSystem = "x86_64-linux";
      myLib = import ./lib;
      defaultOverlay = import ./overlays { metaRulesSrc = inputs.meta-rules-dat; };
      unstableOverlay = import ./overlays/unstable.nix { inherit nixpkgs-unstable; };
      llmAgentsOverlay = import ./overlays/llm-agents.nix { inherit llm-agents; };
      overlays = [
        defaultOverlay
        unstableOverlay
        llmAgentsOverlay
      ];
      pkgs = import nixpkgs {
        system = defaultSystem;
        inherit overlays;
        config.allowUnfreePredicate =
          package:
          builtins.elem (nixpkgs.lib.getName package) [
            "eusoft-ting-en"
            "lceda-pro"
            "windows-chinese-fonts"
          ];
      };
      formatter = pkgs.nixfmt-tree.override {
        settings.formatter.nixfmt.excludes = [ "hosts/*/hardware-configuration.nix" ];
      };
      mkHost = myLib.mkHost {
        inherit
          inputs
          overlays
          myLib
          ;
      };
      commonHostArgs = {
        system = defaultSystem;
        username = "bfmhno3";
        stateVersion = "26.05";
        gitName = "bfmhno3";
        gitEmail = "858446559@qq.com";
      };
    in
    {
      lib = myLib;
      formatter.${defaultSystem} = formatter;
      overlays.default = defaultOverlay;
      packages.${defaultSystem} = import ./pkgs {
        inherit pkgs;
        metaRulesSrc = inputs.meta-rules-dat;
      };

      devShells.${defaultSystem}.default = pkgs.mkShellNoCC {
        packages = [
          formatter
          pkgs.deadnix
          pkgs.just
          pkgs.nh
          pkgs.nix-tree
          pkgs.nix-diff
          pkgs.hyperfine
          pkgs.statix
        ];
      };

      nixosConfigurations = {
        thinkpad-t14s = mkHost (
          commonHostArgs
          // {
            hostName = "thinkpad-t14s";
            hostPath = ./hosts/thinkpad-t14s;
          }
        );
        test-vm = mkHost (
          commonHostArgs
          // {
            hostName = "test-vm";
            hostPath = ./hosts/examples/test-vm;
          }
        );
        racknerd = mkHost (
          commonHostArgs
          // {
            hostName = "racknerd";
            hostPath = ./hosts/racknerd;
          }
        );
        azure = mkHost (
          commonHostArgs
          // {
            username = "joe";
            hostName = "azure";
            hostPath = ./hosts/azure;
            extraModules = [ inputs.disko.nixosModules.disko ];
          }
        );
        rpi5 = mkHost (
          commonHostArgs
          // {
            system = "aarch64-linux";
            hostName = "rpi5";
            hostPath = ./hosts/rpi5;
            stateVersion = "26.11";
            extraModules = [
              inputs.nixos-hardware.nixosModules.raspberry-pi-5
              "${nixpkgs}/nixos/modules/installer/sd-card/sd-image.nix"
            ];
          }
        );
        lowmem-installer = nixpkgs.lib.nixosSystem {
          modules = [ (import ./hosts/lowmem-installer/installer.nix { inherit (inputs) nixos-images; }) ];
        };
        wsl2 = mkHost (
          commonHostArgs
          // {
            username = "joe";
            hostName = "wsl2";
            hostPath = ./hosts/wsl2;
            extraModules = [ inputs.nixos-wsl.nixosModules.default ];
          }
        );
      };

      checks.${defaultSystem} = import ./checks {
        inherit
          self
          inputs
          pkgs
          formatter
          ;
      };
    };
}
