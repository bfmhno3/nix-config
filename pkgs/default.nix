{ pkgs }:
{
  cc-switch = pkgs.callPackage ./cc-switch.nix { };
  cnki-cli = pkgs.callPackage ./cnki-cli.nix { };
  fcitx5-themes-candlelight = pkgs.callPackage ./fcitx5-themes-candlelight.nix { };
  fcitx5-theme-ori = pkgs.callPackage ./fcitx5-theme-ori.nix { };
  google-sans-flex = pkgs.callPackage ./google-sans-flex.nix { };
  illogical-impulse-microtex = pkgs.callPackage ./illogical-impulse-microtex.nix {
    gtksourceviewmm = pkgs.gtksourceviewmm4;
    tinyxml2 = pkgs."tinyxml-2";
  };
  illogical-impulse-quickshell = pkgs.callPackage ./illogical-impulse-quickshell.nix { };
  java-desktop-8375687 = pkgs.callPackage ./java-desktop-8375687.nix { };
  lceda-pro = pkgs.callPackage ./lceda-pro.nix { };
  nyxuri-python = pkgs.callPackage ./nyxuri-python.nix { };
  windows-chinese-fonts = pkgs.callPackage ./windows-chinese-fonts.nix { };
  grub2-theme = pkgs.callPackage ./grub2-theme.nix {
    theme = "tela";
    screen = "1080p";
  };
}
