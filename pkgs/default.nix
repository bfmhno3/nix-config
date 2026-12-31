{ pkgs, metaRulesSrc }:
{
  bbdown = pkgs.callPackage ./bbdown.nix { };
  cc-switch = pkgs.callPackage ./cc-switch.nix { };
  cnki-cli = pkgs.callPackage ./cnki-cli.nix { };
  crossdesk = pkgs.callPackage ./crossdesk.nix { };
  eusoft-ting-en = pkgs.callPackage ./eusoft-ting-en.nix { };
  fcitx5-themes-candlelight = pkgs.callPackage ./fcitx5-themes-candlelight.nix { };
  fcitx5-theme-ori = pkgs.callPackage ./fcitx5-theme-ori.nix { };
  google-sans-flex = pkgs.callPackage ./google-sans-flex.nix { };
  illogical-impulse = pkgs.callPackage ./illogical-impulse.nix {
    inherit (pkgs) illogical-impulse-microtex;
  };
  illogical-impulse-microtex = pkgs.callPackage ./illogical-impulse-microtex.nix {
    tinyxml2 = pkgs."tinyxml-2";
  };
  illogical-impulse-quickshell = pkgs.callPackage ./illogical-impulse-quickshell.nix { };
  java-desktop-8375687 = pkgs.callPackage ./java-desktop-8375687.nix { };
  lceda-pro = pkgs.callPackage ./lceda-pro.nix { };
  meta-rules-dat = pkgs.callPackage ./meta-rules-dat.nix { inherit metaRulesSrc; };
  misterdownloadmanager = pkgs.callPackage ./misterdownloadmanager.nix { };
  mq = pkgs.callPackage ./mq.nix { };
  windows-chinese-fonts = pkgs.callPackage ./windows-chinese-fonts.nix { };
  grub2-theme = pkgs.callPackage ./grub2-theme.nix {
    theme = "tela";
    screen = "1080p";
  };
}
