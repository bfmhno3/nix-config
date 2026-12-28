{
  config,
  lib,
  ...
}:
let
  cfg = config.myHome.desktop.niri.components.nyxmellow;
  noctalia = config.myHome.desktop.niri.components.noctalia;
  themes = import ../themes/names.nix;
in
{
  options.myHome.desktop.niri.components.nyxmellow = {
    enable = lib.mkEnableOption "niri NyxMellow fcitx5 theme";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (builtins.attrValues themes));
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme != null) {
    assertions = [
      {
        assertion = config.myHome.desktop.common.inputMethod.theme == null;
        message = "NyxMellow conflicts with myHome.desktop.common.inputMethod.theme";
      }
      {
        assertion = config.myHome.desktop.common.inputMethod.enable;
        message = "NyxMellow requires myHome.desktop.common.inputMethod.enable";
      }
      {
        assertion = noctalia.enable && noctalia.theme != null;
        message = "NyxMellow requires components.noctalia";
      }
    ];
    # The Noctalia component renders the theme files.
    i18n.inputMethod.fcitx5.settings.addons.classicui.globalSection = {
      Theme = "nyxmellow";
      DarkTheme = "nyxmellow";
    };
  };
}
