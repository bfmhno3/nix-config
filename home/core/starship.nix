{
  config,
  lib,
  ...
}:
let
  cfg = config.myHome.core.starship;
  end4 = "end-4/dots-hyprland";
  nyxuri = "ech678/Nyxuri";
  themes = {
    ${end4} = builtins.fromTOML (builtins.readFile ./themes/end-4/dots-hyprland/starship.toml);
    ${nyxuri} = import ./themes/ech678/nyxuri/starship.nix;
  };
in
{
  options.myHome.core.starship = {
    enable = lib.mkEnableOption "Starship prompt";
    theme = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          end4
          nyxuri
        ]
      );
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
      // themes.${toString cfg.theme} or { };
    };
    home.file.${config.programs.starship.configPath}.force = true;
  };
}
