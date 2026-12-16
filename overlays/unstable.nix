{ nixpkgs-unstable }:
_final: prev: {
  # Packages the stable branch has not caught up with are reachable in
  # modules as pkgs.unstable.<attribute>.
  unstable = import nixpkgs-unstable {
    inherit (prev.stdenv.hostPlatform) system;
    inherit (prev) config;
    overlays = [ (import ./sparkle.nix { inherit (prev) meta-rules-dat; }) ];
  };
}
