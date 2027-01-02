{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.shells.noctalia;
  themes = lib.filterAttrs (_: theme: theme ? noctalia) (import ../../themes);
  theme = themes.${cfg.theme}.noctalia;
  # Session behavior stays the same in every theme.
  settings = lib.foldl' lib.recursiveUpdate { } [
    (import ./settings/idle.nix)
    (import ./settings/session-menu.nix)
    (import ./settings/services.nix)
    theme.settings
  ];
  noctaliaBin = lib.getExe pkgs.noctalia;
in
{
  imports = [
    ./templates.nix
    ./wallpaper.nix
    ./hotspot.nix
    ./nyxmellow.nix
  ];

  options.myHome.desktop.shells.noctalia = {
    enable = lib.mkEnableOption "themed Noctalia shell configuration";
    theme = lib.mkOption {
      type = lib.types.enum (builtins.attrNames themes);
      description = "Theme that provides the Noctalia configuration";
    };
    stateHome = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      internal = true;
      # Nyxuri keeps the state directory Noctalia uses by default.
      default =
        if cfg.theme == "ech678/Nyxuri" then
          null
        else
          "${config.xdg.stateHome}/noctalia-themes/${
            lib.toLower (lib.replaceStrings [ "/" ] [ "-" ] cfg.theme)
          }";
      defaultText = lib.literalMD "a per-theme state directory, or `null` for Noctalia's own";
      description = "NOCTALIA_STATE_HOME of the selected theme";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.noctalia = {
      enable = true;
      settings = lib.mapAttrsRecursive (_: lib.mkDefault) settings;
    };
    # Settings saved from the GUI override config.toml, so each theme keeps its own.
    # The marker creates the state directory and skips the first-run wizard.
    home.file = lib.mkIf (cfg.stateHome != null) {
      "${cfg.stateHome}/noctalia/.setup-complete".text = "";
    };
    xdg.dataFile = lib.mapAttrs' (
      name: font: lib.nameValuePair "fonts/${name}" { source = pkgs.fetchurl font; }
    ) theme.fonts;
    home.packages = [ pkgs.libnotify ];
    home.activation.refreshNyxuriTemplates = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      if [[ -v DRY_RUN ]]; then
        echo 'Would run refreshNyxuriTemplates'
      else
        (
          export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(${pkgs.coreutils}/bin/id -u)}"
          if ${noctaliaBin} msg status >/dev/null 2>&1; then
            ${noctaliaBin} msg config-reload >/dev/null 2>&1 || true
            ${noctaliaBin} msg templates-apply >/dev/null 2>&1 || true
          fi
        )
      fi
    '';
  };
}
