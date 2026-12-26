{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.hyprland.components.kitty;
  theme = "end-4/dots-hyprland";
  search = "launch --location=hsplit --allow-remote-control kitty +kitten ${pkgs.illogical-impulse}/share/illogical-impulse/kitty/search.py @active-kitty-window-id";
in
{
  options.myHome.desktop.hyprland.components.kitty = {
    enable = lib.mkEnableOption "Illogical Impulse kitty configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    programs.kitty = {
      enable = true;
      settings = lib.mapAttrs (_: lib.mkDefault) {
        font_family = ''family="Maple Mono NF CN" features="+calt"'';
        font_size = "11.0";
        disable_ligatures = "never";
        cursor_shape = "beam";
        cursor_trail = 1;
        # Matches the foot padding.
        window_margin_width = "21.75";
        confirm_os_window_close = 0;
        shell = "fish";
      };
      keybindings = lib.mapAttrs (_: lib.mkDefault) {
        "ctrl+c" = "copy_or_interrupt";
        "ctrl+f" = search;
        "kitty_mod+f" = search;
        "page_up" = "scroll_page_up";
        "page_down" = "scroll_page_down";
        "ctrl+plus" = "change_font_size all +1";
        "ctrl+equal" = "change_font_size all +1";
        "ctrl+kp_add" = "change_font_size all +1";
        "ctrl+minus" = "change_font_size all -1";
        "ctrl+underscore" = "change_font_size all -1";
        "ctrl+kp_subtract" = "change_font_size all -1";
        "ctrl+0" = "change_font_size all 0";
        "ctrl+kp_0" = "change_font_size all 0";
      };
      # applycolor.sh renders the palette at runtime.
      extraConfig = "include ${config.xdg.stateHome}/quickshell/user/generated/terminal/kitty-theme.conf";
    };
    home.packages = [ pkgs.fish ];
  };
}
