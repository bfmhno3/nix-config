{ self, pkgs }:
let
  inherit (pkgs) lib;
  hosts = self.nixosConfigurations;
  homeOf = host: host.config.home-manager.users.${host.config.mySystem.core.base.username};
  names = [
    "thinkpad-t14s"
    "wsl2"
    "racknerd"
    "azure"
    "test-vm"
    "rpi5"
  ];
  cacheMatches =
    name:
    let
      settings = hosts.${name}.config.nix.settings;
      expected =
        if
          builtins.elem name [
            "thinkpad-t14s"
            "wsl2"
          ]
        then
          1
        else
          0;
    in
    lib.count (s: s == "https://cache.numtide.com") settings.extra-substituters == expected
    &&
      lib.count (
        s: s == "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ) settings.extra-trusted-public-keys == expected;
  desktop = homeOf hosts.thinkpad-t14s;
  defaults = desktop.xdg.mimeApps.defaultApplications;
  ui = home: home.i18n.inputMethod.fcitx5.settings.addons.classicui.globalSection;
  skins =
    home:
    builtins.filter (
      n:
      builtins.elem n [
        "fcitx5-theme-ori"
        "fcitx5-themes-candlelight"
      ]
    ) (map lib.getName home.i18n.inputMethod.fcitx5.addons);
  variant = homeOf (
    hosts.thinkpad-t14s.extendModules {
      modules = [
        {
          home-manager.users.bfmhno3.myHome = {
            apps = {
              productivity.enable = lib.mkForce false;
              viewer.enable = lib.mkForce false;
              luciole.enable = lib.mkForce false;
              media.enable = lib.mkForce false;
              onlyoffice.enable = lib.mkForce false;
              learning.enable = lib.mkForce false;
            };
            dev.vscode.enable = lib.mkForce false;
            dev.gdb.enable = lib.mkForce false;
            desktop.common.inputMethod.theme = "macOS-dark";
          };
        }
      ];
    }
  );
  packages = map lib.getName variant.home.packages;
  disabled = [
    "google-chrome.desktop"
    "typora.desktop"
    "org.pwmt.zathura.desktop"
    "org.gnome.Loupe.desktop"
    "dev.noctalia.luciole.desktop"
    "mpv.desktop"
    "code.desktop"
    "onlyoffice-desktopeditors.desktop"
    "com.github.johnfactotum.Foliate.desktop"
  ];
in
assert lib.assertMsg (lib.all cacheMatches names) "Numtide cache scope mismatch";
assert lib.assertMsg (
  defaults."x-scheme-handler/https" == [ "google-chrome.desktop" ]
  && defaults."inode/directory" == [ "dev.noctalia.luciole.desktop" ]
  && (ui desktop).Theme == "nyxmellow"
  && (ui desktop).DarkTheme == "nyxmellow"
  && skins desktop == [ ]
) "Unexpected desktop defaults";
assert lib.assertMsg (
  variant.xdg.userDirs.enable
  &&
    lib.intersectLists disabled (
      lib.flatten (builtins.attrValues variant.xdg.mimeApps.defaultApplications)
    ) == [ ]
  && builtins.elem "nautilus" packages
) "Disabled desktop providers still active";
assert lib.assertMsg (
  !variant.myHome.desktop.niri.components.nyxmellow.enable
  && (ui variant).Theme == "macOS-dark"
  && skins variant == [ "fcitx5-themes-candlelight" ]
) "Explicit Fcitx theme ignored";
assert lib.assertMsg (
  lib.count (n: n == "gdb") packages == 1
  && !(variant.home.file ? ".gdbinit")
  && lib.count (n: n == "zed-editor") packages == 1
) "Development tool selection mismatch";
builtins.deepSeq (map (name: hosts.${name}.config.system.build.toplevel.drvPath) names) (
  pkgs.writeText "host-contracts" "ok\n"
)
