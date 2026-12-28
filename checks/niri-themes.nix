{ self, pkgs }:
let
  inherit (pkgs) lib;
  themes = import ../home/desktop/niri/themes/names.nix;
  homeFor =
    theme:
    (self.nixosConfigurations.test-vm.extendModules {
      modules = [
        {
          mySystem.desktop.niri.enable = true;
          home-manager.users.bfmhno3.myHome.desktop = {
            niri = {
              enable = true;
              themes = theme;
            };
            common.inputMethod.enable = true;
          };
        }
      ];
    }).config.home-manager.users.bfmhno3;
  validate =
    theme:
    let
      home = homeFor theme;
      expectsState = theme != themes.nyxuri;
    in
    ''
      config=${home.home-files}/.config
      ${lib.getExe home.programs.noctalia.package} config validate "$config/noctalia/config.toml" 2>&1 | tee log
      if grep -q WARN log; then
        echo ${lib.escapeShellArg "${theme}: noctalia config has warnings"}
        exit 1
      fi
      found=false
      if grep -q NOCTALIA_STATE_HOME "$config/niri/config.kdl"; then found=true; fi
      test "$found" = ${lib.boolToString expectsState}
    '';
in
# Home Manager validates config.kdl while building home-files.
pkgs.runCommand "niri-themes" { } ''
  export HOME="$TMPDIR/home"
  set -o pipefail
  ${lib.concatMapStrings validate (builtins.attrValues themes)}
  touch "$out"
''
