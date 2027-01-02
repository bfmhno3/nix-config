{ lib, pkgs }:
let
  ii = "${pkgs.illogical-impulse}/share/quickshell/ii";
  firstAvailable =
    commands:
    "${ii}/scripts/hyprland/launch_first_available.sh ${
      lib.concatMapStringsSep " " (c: "'${c}'") commands
    }";
in
{
  terminal = firstAvailable [
    "foot"
    "kitty -1"
    "alacritty"
    "wezterm"
    "konsole"
    "kgx"
    "uxterm"
    "xterm"
  ];
  fileManager = firstAvailable [
    "dolphin"
    "nautilus"
    "nemo"
    "thunar"
    "kitty -1 fish -c yazi"
  ];
  browser = firstAvailable [
    "google-chrome-stable"
    "zen-browser"
    "firefox"
    "brave"
    "chromium"
    "microsoft-edge-stable"
    "opera"
    "librewolf"
  ];
  codeEditor = firstAvailable [
    "windsurf"
    "antigravity"
    "code"
    "codium"
    "cursor"
    "zed"
    "zedit"
    "zeditor"
    "kate"
    "gnome-text-editor"
    "emacs"
    "command -v nvim && kitty -1 nvim"
    "command -v micro && kitty -1 micro"
  ];
  officeSoftware = firstAvailable [
    "wps"
    "onlyoffice-desktopeditors"
    "libreoffice"
  ];
  textEditor = firstAvailable [
    "kate"
    "gnome-text-editor"
    "emacs"
  ];
  volumeMixer = firstAvailable [
    "pavucontrol-qt"
    "pavucontrol"
  ];
  settings = "XDG_CURRENT_DESKTOP=gnome ${
    firstAvailable [
      "qs -p ${ii}/settings.qml"
      "systemsettings"
      "gnome-control-center"
      "better-control"
    ]
  }";
  taskManager = firstAvailable [
    "gnome-system-monitor"
    "plasma-systemmonitor --page-name Processes"
    "command -v btop && kitty -1 fish -c btop"
  ];
}
