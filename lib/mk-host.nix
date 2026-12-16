{
  inputs,
  overlays,
  myLib,
}:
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
inputs.nixpkgs.lib.nixosSystem {
  specialArgs = { inherit inputs myLib; };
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
    ../modules
    hostPath
    inputs.home-manager.nixosModules.home-manager
    {
      home-manager = {
        useGlobalPkgs = true;
        sharedModules = [ ../home ];
        useUserPackages = true;
        extraSpecialArgs = { inherit inputs myLib; };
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
}
