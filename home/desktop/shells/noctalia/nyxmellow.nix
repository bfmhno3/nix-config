{
  config,
  lib,
  pkgs,
  ...
}:
let
  noctalia = config.myHome.desktop.shells.noctalia;
  inherit (config.myHome.desktop.common) inputMethod;
  inherit (config.xdg) dataHome;
  templates = ./templates;
  template = file: {
    input_path = "${templates}/nyxmellow/${file}";
    output_path = "${dataHome}/fcitx5/themes/nyxmellow/${file}";
  };
in
{
  options.myHome.desktop.shells.noctalia.nyxmellow.enable = lib.mkOption {
    type = lib.types.bool;
    default = noctalia.enable && inputMethod.enable && inputMethod.theme == null;
    defaultText = lib.literalMD "enabled with Noctalia when the input method has no explicit theme";
    description = "Whether to render the NyxMellow fcitx5 theme with the Noctalia palette";
  };

  config = lib.mkIf noctalia.nyxmellow.enable {
    assertions = [
      {
        assertion = inputMethod.theme == null;
        message = "NyxMellow conflicts with myHome.desktop.common.inputMethod.theme";
      }
      {
        assertion = inputMethod.enable;
        message = "NyxMellow requires myHome.desktop.common.inputMethod.enable";
      }
      {
        assertion = noctalia.enable;
        message = "NyxMellow requires myHome.desktop.shells.noctalia";
      }
    ];
    myHome.desktop.shells.noctalia.templates = {
      nyxmellow_theme = template "theme.conf";
      nyxmellow_panel = template "panel.svg";
      nyxmellow_highlight = template "highlight.svg" // {
        post_hook = "${pkgs.systemd}/bin/busctl --user --auto-start=no call org.fcitx.Fcitx5 /controller org.fcitx.Fcitx.Controller1 ReloadAddonConfig s classicui >/dev/null 2>&1 || true";
      };
    };
    i18n.inputMethod.fcitx5.settings.addons.classicui.globalSection = {
      Theme = "nyxmellow";
      DarkTheme = "nyxmellow";
    };
  };
}
