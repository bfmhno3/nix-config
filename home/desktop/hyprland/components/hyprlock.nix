{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.hyprland.components.hyprlock;
  theme = "end-4/dots-hyprland";
  share = "${pkgs.illogical-impulse}/share/illogical-impulse";
  palette = "${config.xdg.stateHome}/quickshell/user/generated/hypr/hyprlock-colors.conf";
  label =
    text: font_size: halign: valign: position: extra:
    {
      monitor = "";
      color = "$text_color";
      font_family = "$font_family";
      inherit
        text
        font_size
        halign
        valign
        position
        ;
    }
    // extra;
  clock.font_family = "$font_family_clock";
in
{
  options.myHome.desktop.hyprland.components.hyprlock = {
    enable = lib.mkEnableOption "Illogical Impulse hyprlock configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    programs.hyprlock = {
      enable = true;
      settings = lib.mapAttrs (_: lib.mkDefault) {
        # Defines the variables below.
        source = palette;
        background.color = "rgba(181818FF)";
        input-field = {
          monitor = "";
          size = "250, 50";
          outline_thickness = 2;
          dots_size = 0.1;
          dots_spacing = 0.3;
          outer_color = "$entry_border_color";
          inner_color = "$entry_background_color";
          font_color = "$entry_color";
          fade_on_empty = true;
          position = "0, 20";
          halign = "center";
          valign = "center";
        };
        label = [
          (label "$LAYOUT" 14 "right" "bottom" "-30, 30" { })
          (label "cmd[update:250] ${share}/hyprlock/check-capslock.sh" 13 "center" "center" "0, -25" { })
          (label "$TIME" 65 "center" "center" "0, 300" clock)
          (label "cmd[update:5000] date +\"%A, %B %d\"" 17 "center" "center" "0, 240" clock)
          (label "    $USER" 20 "center" "bottom" "0, 50" { })
          (label "cmd[update:5000] ${share}/hyprlock/status.sh" 14 "left" "top" "30, -30" { })
        ];
      };
    };
    # Replaces the regular file left by the former activation script.
    xdg.configFile."hypr/hyprlock.conf".force = true;
    myHome.desktop.hyprland.components.matugen.templates.hyprlock = {
      input = "${share}/templates/hyprland/hyprlock-colors.conf";
      output = palette;
      seed = "${share}/seeds/colors.conf";
    };
  };
}
