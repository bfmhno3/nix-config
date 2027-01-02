{
  config,
  lib,
  ...
}:
let
  cfg = config.myHome.core.starship;
  themes = lib.filterAttrs (_: theme: theme ? starship) (import ../desktop/themes);
in
{
  options.myHome.core.starship = {
    enable = lib.mkEnableOption "Starship prompt";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (builtins.attrNames themes));
      default = null;
    };
  };

  config = lib.mkIf cfg.enable {
    programs.starship = {
      enable = lib.mkForce true;
      settings = {
        add_newline = false;
        aws.disabled = true;
        gcloud.disabled = true;
        line_break.disabled = true;
      }
      // lib.optionalAttrs (cfg.theme != null) (themes.${cfg.theme}.starship { inherit lib; });
    };
    home.file.${config.programs.starship.configPath}.force = true;
  };
}
