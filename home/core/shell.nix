{ config, lib, ... }:
let
  cfg = config.myHome.core.shell;
in
{
  options.myHome.core.shell.enable = lib.mkEnableOption "interactive shell configuration";
  config = lib.mkIf cfg.enable {
    home.shellAliases.g = "git";
    programs.bash.enable = true;

    programs.fish.enable = true;
  };
}
