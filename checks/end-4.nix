{ self, pkgs }:
let
  inherit (pkgs) lib;
  host = self.nixosConfigurations.test-vm.extendModules {
    modules = [
      {
        mySystem.desktop.hyprland.enable = true;
        home-manager.users.bfmhno3.myHome.desktop.hyprland = {
          enable = true;
          themes = "end-4/dots-hyprland";
        };
      }
    ];
  };
  home = host.config.home-manager.users.bfmhno3;
  inherit (home.home) homeDirectory;
  seeds = lib.filter (template: template.seed != null) (
    builtins.attrValues home.myHome.desktop.hyprland.components.matugen.templates
  );
in
pkgs.runCommand "end-4-desktop" { nativeBuildInputs = [ pkgs.fuzzel ]; } ''
  export HOME="$TMPDIR/home" XDG_RUNTIME_DIR="$TMPDIR/run"
  mkdir -m 700 "$XDG_RUNTIME_DIR"
  inHome() { echo "$HOME''${1#${homeDirectory}}"; }
  ${lib.concatMapStrings (template: ''
    install -Dm644 ${template.seed} "$(inHome ${template.output})"
  '') seeds}
  touch "$HOME/.local/state/quickshell/user/generated/hypr/overrides.lua"

  config=${home.home-files}/.config
  ${lib.getExe' home.wayland.windowManager.hyprland.package "Hyprland"} --verify-config --config "$config/hypr/hyprland.lua"
  substitute "$config/fuzzel/fuzzel.ini" fuzzel.ini --replace-fail ${homeDirectory} "$HOME"
  fuzzel --check-config --config fuzzel.ini
  test -f "$config/quickshell/ii/shell.qml"

  ln -s ${host.config.system.build.toplevel} "$out"
''
