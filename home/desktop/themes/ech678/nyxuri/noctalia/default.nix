{
  settings =
    import ./bar.nix
    // import ./colors.nix
    // import ./desktop-widgets.nix
    // import ./dock.nix
    // import ./hot-corners.nix
    // import ./lockscreen.nix
    // import ./notifications.nix
    // import ./panels.nix
    // import ./wallpaper.nix;
  niri = import ./niri-rules.nix;
  wallpaper = {
    name = "lawson_fuji.webp";
    url = "https://raw.githubusercontent.com/ech678/Nyxuri/0c95db1e773a85eeea9deec16dbafdf981e4c421/plugins/wallpapers/lawson_fuji.webp";
    hash = "sha256-cU2ct9a7Cjw201phBKrTd1MM/8MWfGZUvaTlFRehkLo=";
  };
  fonts = { };
}
