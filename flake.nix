{
  description = "Modular NixOS and Home Manager configuration";

  inputs = {
    # Keep upstream's nixpkgs pin to match its Cachix builds.
    daeuniverse.url = "github:daeuniverse/flake.nix";
    llm-agents.url = "github:numtide/llm-agents.nix";
    meta-rules-dat = {
      url = "github:MetaCubeX/meta-rules-dat/release";
      flake = false;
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
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nyxuri = {
      url = "github:ech678/Nyxuri/main";
      flake = false;
    };
    luciole.url = "github:noctalia-dev/luciole/cachix";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      ...
    }:
    let
      defaultSystem = "x86_64-linux";
      defaultOverlay = import ./overlays { metaRulesSrc = inputs.meta-rules-dat; };
      unstableOverlay = import ./overlays/unstable.nix { inherit nixpkgs-unstable; };
      overlays = [
        defaultOverlay
        unstableOverlay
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
      mkHost =
        {
          system,
          hostName,
          hostPath,
          username,
          stateVersion,
          gitName,
          gitEmail,
          extraModules ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            {
              nixpkgs = {
                hostPlatform = system;
                inherit overlays;
              };
              mySystem.core.base = {
                enable = true;
                inherit hostName username stateVersion;
              };
            }
            inputs.sops-nix.nixosModules.sops
            ./modules
            hostPath
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                sharedModules = [ ./home ];
                useUserPackages = true;
                extraSpecialArgs = { inherit inputs; };
                users.${username} = {
                  imports = [ (hostPath + "/home.nix") ];
                  myHome.core = {
                    user = {
                      enable = true;
                      inherit username stateVersion;
                    };
                    git = {
                      name = gitName;
                      email = gitEmail;
                    };
                  };
                };
              };
            }
          ]
          ++ extraModules;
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

      checks.${defaultSystem} = import ./checks.nix {
        inherit
          self
          inputs
          pkgs
          formatter
          ;
      };
    };
}
