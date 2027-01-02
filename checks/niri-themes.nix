{ self, pkgs }:
let
  inherit (pkgs) lib;
  nyxuri = "ech678/Nyxuri";
  amber = "lukasz-sz96/nixos-config";
  noctara = "deadduck-09/Noctara-Dots";
  homeFor =
    desktop:
    (self.nixosConfigurations.test-vm.extendModules {
      modules = [
        {
          mySystem.desktop.niri.enable = true;
          home-manager.users.bfmhno3.myHome.desktop = lib.recursiveUpdate desktop {
            common.inputMethod.enable = true;
          };
        }
      ];
    }).config.home-manager.users.bfmhno3;
  validate =
    desktop:
    let
      home = homeFor desktop;
      shellTheme = desktop.shells.noctalia.theme or desktop.theme;
      isNyxuri = shellTheme == nyxuri;
      label = lib.escapeShellArg "niri ${desktop.theme}, noctalia ${shellTheme}";
    in
    ''
      echo ${label}
      config=${home.home-files}/.config
      ${lib.getExe home.programs.noctalia.package} config validate "$config/noctalia/config.toml" 2>&1 | tee log
      if grep -q WARN log; then
        echo ${label}": noctalia config has warnings"
        exit 1
      fi
      # The wallpaper rules and the state directory follow the Noctalia theme.
      found=false
      if grep -q 'background-color "transparent"' "$config/niri/config.kdl"; then found=true; fi
      test "$found" = ${lib.boolToString isNyxuri}
      found=false
      if grep -q NOCTALIA_STATE_HOME "$config/niri/config.kdl"; then found=true; fi
      test "$found" = ${lib.boolToString (!isNyxuri)}
    '';
in
# Home Manager validates config.kdl while building home-files.
pkgs.runCommand "niri-themes" { } ''
  export HOME="$TMPDIR/home"
  set -o pipefail
  ${lib.concatMapStrings validate [
    { theme = nyxuri; }
    { theme = amber; }
    { theme = noctara; }
    {
      theme = nyxuri;
      shells.noctalia.theme = noctara;
    }
    {
      theme = amber;
      shells.noctalia.theme = nyxuri;
    }
  ]}
  touch "$out"
''
