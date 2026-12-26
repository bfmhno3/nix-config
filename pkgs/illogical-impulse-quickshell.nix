{
  lib,
  stdenvNoCC,
  quickshell,
  gsettings-desktop-schemas,
  kdePackages,
  qt6,
}:
stdenvNoCC.mkDerivation {
  pname = "illogical-impulse-quickshell";
  inherit (quickshell) version;

  dontUnpack = true;
  dontWrapQtApps = true;
  nativeBuildInputs = [ qt6.wrapQtAppsHook ];
  buildInputs = [
    qt6.qtbase
    qt6.qt5compat
    qt6.qtimageformats
    qt6.qtmultimedia
    qt6.qtpositioning
    qt6.qtquicktimeline
    qt6.qtsensors
    qt6.qtsvg
    qt6.qttranslations
    qt6.qtvirtualkeyboard
    qt6.qtwayland
    qt6.qtwebsockets
    kdePackages.kirigami
    kdePackages.syntax-highlighting
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin"
    makeQtWrapper ${lib.getExe quickshell} "$out/bin/quickshell" \
      --prefix XDG_DATA_DIRS : "${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name}"
    ln -s quickshell "$out/bin/qs"
    runHook postInstall
  '';

  meta = quickshell.meta // {
    description = "Quickshell with the QML modules used by Illogical Impulse";
  };
}
