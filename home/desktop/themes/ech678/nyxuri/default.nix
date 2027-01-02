{
  fastfetch = import ./fastfetch.nix;
  fish = import ./fish.nix;
  kitty = import ./kitty.nix;
  niri = import ./niri;
  niriShellBinds = import ./niri/shell-binds.nix;
  noctalia = import ./noctalia;
  starship = import ./starship.nix;
  zed = import ./zed.nix;
}
