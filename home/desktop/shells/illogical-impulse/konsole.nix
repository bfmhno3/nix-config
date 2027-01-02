{
  config,
  lib,
  pkgs,
  ...
}:
let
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
  config = lib.mkIf config.myHome.desktop.shells.illogicalImpulse.enable {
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
