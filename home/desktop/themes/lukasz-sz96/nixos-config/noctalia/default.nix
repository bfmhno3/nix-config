{
  settings =
    import ./bar.nix
    // import ./colors.nix
    // import ./notifications.nix
    // import ./panels.nix
    // import ./wallpaper.nix;
  niri = import ./niri-rules.nix;
  wallpaper = {
    name = "arashiyama-autumn.jpg";
    url = "https://upload.wikimedia.org/wikipedia/commons/c/c2/Arashiyama%2C_Part_II_-_Arashiyama7534.jpg";
    hash = "sha256-wLAR7yJMPVfsTOrUVcmznk8mOVZdFcb/6KVRq49Cfhs=";
  };
  fonts = { };
}
