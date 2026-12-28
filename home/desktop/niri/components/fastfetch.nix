{ config, lib, ... }:
let
  cfg = config.myHome.desktop.niri.components.fastfetch;
  themes = import ../themes/names.nix;
  settings = {
    ${themes.nyxuri} = ../themes/ech678/nyxuri/fastfetch.nix;
    ${themes.amber} = ../themes/lukasz-sz96/nixos-config/fastfetch.nix;
    ${themes.noctara} = ../themes/deadduck-09/noctara-dots/fastfetch.nix;
  };
in
{
  options.myHome.desktop.niri.components.fastfetch = {
    enable = lib.mkEnableOption "niri fastfetch configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (builtins.attrValues themes));
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme != null) {
    programs.fastfetch = {
      enable = true;
      package = lib.mkIf config.myHome.core.packages.enable null;
      settings = import settings.${cfg.theme};
    };
  };
}
