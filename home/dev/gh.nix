{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.dev.gh;
in
{
  options.myHome.dev.gh.enable = lib.mkEnableOption "GitHub CLI";
  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.gh ];
    # Declared here because `gh auth setup-git` cannot write the read-only Git config.
    programs.git.settings.credential =
      lib.genAttrs [ "https://github.com" "https://gist.github.com" ]
        (_: {
          helper = "!${lib.getExe pkgs.gh} auth git-credential";
        });
  };
}
