{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.hyprland.components.kde;
  theme = "end-4/dots-hyprland";
  assets = ../themes/end-4/dots-hyprland;
in
{
  options.myHome.desktop.hyprland.components.kde = {
    enable = lib.mkEnableOption "Illogical Impulse KDE application settings";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    # KDE applications and kde-material-you-colors rewrite these files, so only the declared keys are set.
    qt.kde.settings = lib.mapAttrsRecursive (_: lib.mkDefault) (import (assets + "/kde.nix"));
    xdg.configFile."kde-material-you-colors/config.conf".text = lib.generators.toINI { } {
      CUSTOM = {
        monitor = 0;
        file = "${config.xdg.stateHome}/quickshell/user/generated/wallpaper/path.txt";
        custom_colors_list = "#ED8796 #A6DA95 #EED49F #8AADF4 #F5BDE6 #8BD5CA #f5a97f";
        ncolor = 0;
        # nixpkgs lacks breeze-plus.
        iconslight = "breeze";
        iconsdark = "breeze-dark";
        pywal = "False";
        scheme_variant = 5;
        chroma_multiplier = 1;
        tone_multiplier = 1;
      };
    };
    home.packages = with pkgs; [
      darkly
      kdePackages.breeze
      kdePackages.breeze-icons
      kdePackages.dolphin
      kdePackages.kde-cli-tools
      kdePackages.systemsettings
    ];
  };
}
