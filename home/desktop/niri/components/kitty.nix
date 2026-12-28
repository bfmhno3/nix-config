{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.niri.components.kitty;
  end4 = config.myHome.desktop.hyprland.components.kitty;
  themes = import ../themes/names.nix;

  nerdFont = size: {
    name = "JetBrainsMono Nerd Font";
    inherit size;
  };
  upstreamKeys = {
    "ctrl+c" = "copy_or_interrupt";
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
  variants = {
    ${themes.nyxuri} = {
      font = {
        name = "JetBrains Mono";
        size = 12;
      };
      settings = {
        window_padding_width = 5;
        hide_window_decorations = true;
        background_opacity = "0.9";
        remember_window_size = false;
        cursor_shape = "block";
        copy_on_select = false;
      };
      keybindings = {
        "ctrl+backspace" = "send_text all \\x17";
        "ctrl+delete" = "send_text all \\x1bd";
        "ctrl+equal" = "change_font_size all +1.0";
        "ctrl+minus" = "change_font_size all -1.0";
        "ctrl+0" = "change_font_size all 0";
      };
      mouseBindings = {
        "ctrl+scroll_up" = "change_font_size all +1.0";
        "ctrl+scroll_down" = "change_font_size all -1.0";
      };
    };
    ${themes.amber} = {
      font = nerdFont 13;
      settings = {
        background_opacity = "0.52";
        window_margin_width = 14;
        cursor_shape = "beam";
      };
      keybindings = upstreamKeys;
      mouseBindings = { };
    };
    ${themes.noctara} = {
      font = nerdFont 11;
      settings = {
        background_opacity = "0.95";
        background_blur = 1;
        window_padding_width = "1 10";
        cursor_shape = "beam";
        cursor_blink_interval = 0;
        mouse_hide_wait = "2.0";
        url_style = "dotted";
        enable_audio_bell = false;
        modify_font = "cell_height 120%";
      };
      keybindings = upstreamKeys;
      mouseBindings = { };
    };
  };
  variant = variants.${cfg.theme};
in
{
  options.myHome.desktop.niri.components.kitty = {
    enable = lib.mkEnableOption "niri kitty configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (builtins.attrValues themes));
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme != null) {
    assertions = [
      {
        assertion = !(end4.enable && end4.theme == "end-4/dots-hyprland");
        message = "niri kitty and end-4 kitty both manage ~/.config/kitty";
      }
    ];
    programs.kitty = {
      enable = true;
      font = lib.mapAttrs (_: lib.mkDefault) variant.font;
      shellIntegration.mode = lib.mkDefault "no-cursor";
      settings = lib.mapAttrs (_: lib.mkDefault) (
        {
          confirm_os_window_close = 0;
          shell = "fish";
          cursor_trail = 1;
        }
        // variant.settings
      );
      keybindings = lib.mapAttrs (_: lib.mkDefault) variant.keybindings;
      mouseBindings = lib.mapAttrs (_: lib.mkDefault) variant.mouseBindings;
      # Noctalia renders the palette at runtime.
      extraConfig = "include ${config.xdg.configHome}/kitty/themes/noctalia.conf";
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
