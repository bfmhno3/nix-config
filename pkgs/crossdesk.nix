{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  at-spi2-core,
  dbus,
  expat,
  freetype,
  fribidi,
  libayatana-appindicator,
  libdrm,
  libGL,
  libpulseaudio,
  libsecret,
  libx11,
  libxcb,
  libxcursor,
  libxext,
  libxfixes,
  libxft,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxtst,
  pipewire,
  systemdLibs,
  wayland,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "crossdesk";
  version = "1.7.14-1-20261228";

  src = fetchurl {
    url = "https://github.com/kunkundi/crossdesk/releases/download/v${finalAttrs.version}/crossdesk-linux-amd64-v${finalAttrs.version}.deb";
    hash = "sha256-iqHvQHgmfk3+naTkpHVMz1Rz/9/SdhArUSEgR2cZjFk=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    at-spi2-core
    dbus
    expat
    freetype
    fribidi
    libGL
    libpulseaudio
    libx11
    libxcb
    libxcursor
    libxext
    libxfixes
    libxft
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxtst
    stdenv.cc.cc.lib
    systemdLibs
    wayland
    zlib
  ];

  # The client and the Slint toolkit library dlopen these.
  appendRunpaths = [
    (lib.makeLibraryPath [
      alsa-lib
      libayatana-appindicator
      libdrm
      libGL
      libsecret
      libx11
      libxcb
      libxcursor
      libxi
      libxkbcommon
      libxrandr
      libxrender
      libxscrnsaver
      pipewire
      wayland
    ])
  ];

  unpackPhase = "dpkg-deb -x $src .";

  # Only the client is installed: the login-screen units, updater and helper
  # scripts assume an apt-managed system.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/crossdesk
    cp usr/lib/crossdesk/{crossdesk-bin,libslint_cpp.so} $out/lib/crossdesk/
    cp -r usr/share $out/
    makeWrapper $out/lib/crossdesk/crossdesk-bin $out/bin/crossdesk \
      --set-default FONTCONFIG_FILE /etc/fonts/fonts.conf
    substituteInPlace $out/share/applications/*.desktop \
      --replace-fail Exec=/usr/bin/crossdesk Exec=crossdesk

    runHook postInstall
  '';

  preFixup = "addAutoPatchelfSearchPath $out/lib/crossdesk";

  meta = {
    description = "Cross-platform remote desktop client";
    homepage = "https://github.com/kunkundi/crossdesk";
    license = lib.licenses.gpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "crossdesk";
    platforms = [ "x86_64-linux" ];
  };
})
