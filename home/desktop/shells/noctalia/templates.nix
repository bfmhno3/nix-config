{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.shells.noctalia;
  inherit (config.myHome.desktop.programs) kitty;
  inherit (config.xdg) configHome;
  templates = ./templates;

  # Noctalia's sync_color_scheme covers the portal color scheme; GTK 3 and Chromium also need these.
  syncGtkTheme = lib.getExe (
    pkgs.writeShellApplication {
      name = "nyxuri-sync-gtk-theme";
      runtimeInputs = [
        pkgs.coreutils
        pkgs.crudini
        pkgs.dconf
      ];
      text = ''
        if [[ $NOCTALIA_THEME_MODE == light ]]; then
          theme=adw-gtk3 dark=false
        else
          theme=adw-gtk3-dark dark=true
        fi
        dconf write /org/gnome/desktop/interface/gtk-theme "'$theme'"
        for version in gtk-3.0 gtk-4.0; do
          mkdir -p "${configHome}/$version"
          crudini --set "${configHome}/$version/settings.ini" Settings gtk-theme-name "$theme"
          crudini --set "${configHome}/$version/settings.ini" Settings gtk-application-prefer-dark-theme "$dark"
        done
      '';
    }
  );
  indexed = lib.listToAttrs (
    lib.imap0 (index: name: lib.nameValuePair name (cfg.templates.${name} // { inherit index; })) (
      builtins.attrNames cfg.templates
    )
  );
in
{
  options.myHome.desktop.shells.noctalia.templates = lib.mkOption {
    type = lib.types.attrsOf (lib.types.attrsOf lib.types.str);
    default = { };
    description = "Noctalia user templates rendered on every color change";
  };

  config = lib.mkIf cfg.enable {
    myHome.desktop.shells.noctalia.templates = {
      nyxuri_gtk3 = {
        input_path = "${templates}/gtk-3.0.css";
        output_path = "${configHome}/gtk-3.0/gtk.css";
      };
      nyxuri_gtk4 = {
        input_path = "${templates}/gtk-4.0.css";
        output_path = "${configHome}/gtk-4.0/gtk.css";
      };
      # The built-in kitty template edits kitty.conf, which Home Manager owns.
      nyxuri_kitty = lib.mkIf kitty.enable {
        input_path = "${pkgs.noctalia}/share/noctalia/assets/templates/kitty/kitty.conf";
        output_path = "${configHome}/kitty/themes/noctalia.conf";
        post_hook = "${pkgs.procps}/bin/pkill -USR1 kitty || true";
      };
    };
    programs.noctalia.settings = {
      hooks.theme_mode_changed = lib.mkDefault syncGtkTheme;
      theme.sync_color_scheme = lib.mkDefault true;
      theme.templates = {
        builtin_ids = lib.mkDefault ([ "qt" ] ++ lib.optional config.myHome.apps.luciole.enable "luciole");
        community_ids = lib.mkDefault [ ];
        user = indexed;
      };
    };
    # Noctalia renders the palette at runtime.
    programs.kitty.extraConfig = lib.mkIf kitty.enable "include ${configHome}/kitty/themes/noctalia.conf";
    home.packages = [ pkgs.adw-gtk3 ];
  };
}
