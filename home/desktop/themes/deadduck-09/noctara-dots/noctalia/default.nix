{
  settings =
    import ./bar.nix
    // import ./colors.nix
    // import ./desktop-widgets.nix
    // import ./dock.nix
    // import ./lockscreen.nix
    // import ./notifications.nix
    // import ./panels.nix
    // import ./wallpaper.nix;
  niri = import ./niri-rules.nix;
  wallpaper = {
    name = "noctara-wall.png";
    url = "https://raw.githubusercontent.com/deadduck-09/Noctara-Dots/6d8ca934b7588530ae52d9ba1c26134159b091ab/Pictures/Wallpapers/noctara-wall.png";
    hash = "sha256-bN/D8AM7Eh9HfHLjhHGS/P6ezRO9UXVwv1VPQqRgp5o=";
  };
  fonts."Minecraft.ttf" = {
    url = "https://raw.githubusercontent.com/deadduck-09/Noctara-Dots/6d8ca934b7588530ae52d9ba1c26134159b091ab/local/share/fonts/minecraft/Minecraft.ttf";
    hash = "sha256-vUcxTTAeUP9NEJv/KN/PY3y36xOUVIAlmHi4SIdazGU=";
  };
}
