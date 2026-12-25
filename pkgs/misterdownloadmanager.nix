{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  dbus,
  libGL,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrender,
  vulkan-loader,
  wayland,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "misterdownloadmanager";
  version = "0.6.1";

  src = fetchurl {
    url = "https://github.com/anefzaoui/misterdownloadmanager/releases/download/v${finalAttrs.version}/MisterDownloadManager-${finalAttrs.version}-linux-x86_64.deb";
    hash = "sha256-Uhap6qwf9roSmn9egUKlu5fQtyxEB9ZImCplw/jjWAw=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
  ];

  buildInputs = [ stdenv.cc.cc.lib ];

  # The window toolkit dlopens these.
  runtimeDependencies = [
    dbus
    libGL
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrender
    vulkan-loader
    wayland
  ];

  unpackPhase = "dpkg-deb -x $src .";

  # The app registers its browser native messaging host per user at each start,
  # so the system-wide manifests under etc/ are not installed.
  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r usr/bin usr/share $out/

    runHook postInstall
  '';

  meta = {
    description = "Multi-connection download manager with video and torrent support";
    homepage = "https://github.com/anefzaoui/misterdownloadmanager";
    license = lib.licenses.gpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "misterdownloadmanager";
    platforms = [ "x86_64-linux" ];
  };
})
