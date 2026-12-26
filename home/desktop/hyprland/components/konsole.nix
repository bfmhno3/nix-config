{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.hyprland.components.konsole;
  theme = "end-4/dots-hyprland";
  profileName = "Profile 1.profile";
  profile = pkgs.writeText "konsole-profile" (
    lib.generators.toINI { } {
      # kde-material-you-colors generates the color scheme.
      Appearance.ColorScheme = "MaterialYou";
      General = {
        Command = lib.getExe pkgs.fish;
        Environment = "COLORTERM=truecolor";
        Name = "Profile 1";
        Parent = "FALLBACK/";
      };
      Keyboard.KeyBindings = "default";
    }
  );
in
{
  options.myHome.desktop.hyprland.components.konsole = {
    enable = lib.mkEnableOption "Illogical Impulse Konsole configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    qt.kde.settings.konsolerc = {
      "Desktop Entry".DefaultProfile = lib.mkDefault profileName;
      General.ConfigVersion = lib.mkDefault 1;
      KonsoleWindow.UseSingleInstance = lib.mkDefault true;
    };
    # kde-material-you-colors rewrites the default profile, so it cannot be a store link.
    home.activation.seedKonsoleProfile = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      profile="${config.xdg.dataHome}/konsole/${profileName}"
      [[ -e $profile ]] || run install -Dm644 ${profile} "$profile"
    '';
    xdg.dataFile."kxmlgui5/konsole/sessionui.rc".source =
      "${pkgs.illogical-impulse}/share/illogical-impulse/konsole/sessionui.rc";
    home.packages = [ pkgs.kdePackages.konsole ];
  };
}
