{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.niri.components.kitty;
  terminals = config.myHome.desktop.hyprland.components.terminals;
  theme = "ech678/Nyxuri";
in
{
  options.myHome.desktop.niri.components.kitty = {
    enable = lib.mkEnableOption "Nyxuri kitty configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    assertions = [
      {
        assertion = !(terminals.enable && terminals.theme == "end-4/dots-hyprland");
        message = "Nyxuri kitty and end-4 terminals both manage ~/.config/kitty";
      }
    ];
    programs.kitty = {
      enable = true;
      font = {
        name = lib.mkDefault "JetBrains Mono";
        size = lib.mkDefault 12;
      };
      shellIntegration.mode = lib.mkDefault "no-cursor";
      settings = lib.mapAttrs (_: lib.mkDefault) {
        window_padding_width = 5;
        hide_window_decorations = true;
        background_opacity = "0.9";
        remember_window_size = false;
        confirm_os_window_close = 0;
        shell = "fish";
        cursor_trail = 1;
        cursor_shape = "block";
        copy_on_select = false;
      };
      keybindings = lib.mapAttrs (_: lib.mkDefault) {
        "ctrl+backspace" = "send_text all \\x17";
        "ctrl+delete" = "send_text all \\x1bd";
        "ctrl+equal" = "change_font_size all +1.0";
        "ctrl+minus" = "change_font_size all -1.0";
        "ctrl+0" = "change_font_size all 0";
      };
      mouseBindings = lib.mapAttrs (_: lib.mkDefault) {
        "ctrl+scroll_up" = "change_font_size all +1.0";
        "ctrl+scroll_down" = "change_font_size all -1.0";
      };
      # Noctalia renders the palette at runtime.
      extraConfig = "include ${config.xdg.configHome}/kitty/themes/nyxuri.conf";
    };
    # Replaces the regular file left by the reconciled configuration.
    xdg.configFile."kitty/kitty.conf".force = true;
    home.packages = [
      pkgs.fish
      pkgs.wl-clipboard
    ];
    xdg.terminal-exec = {
      enable = true;
      settings.default = [ "kitty.desktop" ];
    };
  };
}
