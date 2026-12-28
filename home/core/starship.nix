{
  config,
  lib,
  ...
}:
let
  cfg = config.myHome.core.starship;
  end4 = "end-4/dots-hyprland";
  niriThemes = import ../desktop/niri/themes/names.nix;
  end4Prompt = import ./themes/end-4/dots-hyprland/starship.nix;
  glyph = code: builtins.fromJSON ''"\u${code}"'';
  # ANSI names follow the palette Noctalia renders for the terminal.
  recolor =
    replacements:
    lib.mapAttrsRecursive (
      _: value:
      if lib.isString value then
        lib.replaceStrings (lib.attrNames replacements) (lib.attrValues replacements) value
      else
        value
    ) end4Prompt;
  palette = {
    "235" = "white";
    "240" = "black";
    "243" = "white";
    "244" = "red";
    "245" = "bright-black";
    "252" = "bright-black";
    "255" = "white";
  };
  themes = {
    ${end4} = end4Prompt;
    ${niriThemes.nyxuri} = import ./themes/ech678/nyxuri/starship.nix;
    ${niriThemes.amber} = recolor palette;
    ${niriThemes.noctara} = recolor (
      palette
      // {
        "243" = "blue";
        "255" = "purple";
        # Arrow separators instead of rounded caps.
        ${glyph "e0b6"} = " ";
        ${glyph "e0b4"} = glyph "e0b0";
      }
    );
  };
in
{
  options.myHome.core.starship = {
    enable = lib.mkEnableOption "Starship prompt";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum ([ end4 ] ++ builtins.attrValues niriThemes));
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
