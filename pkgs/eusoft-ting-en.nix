{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  buildFHSEnv,
}:
let
  pname = "eusoft-ting-en";
  version = "26.10.1";
  unwrapped = stdenvNoCC.mkDerivation {
    pname = "${pname}-unwrapped";
    inherit version;
    # The URL is unversioned; the query string only names the fetched release.
    src = fetchurl {
      url = "https://static-asia.frdic.com/pkg/ting_en/ting_en.deb?v=${version}";
      name = "ting_en-${version}.deb";
      hash = "sha256-q9ds1U9TkYpWOaO/uWX7J4L2pWgzm240DmIBIoQdZCA=";
    };
    nativeBuildInputs = [ dpkg ];
    unpackPhase = "dpkg-deb -x $src .";
    # Prebuilt Electron and its bundled libraries run unmodified inside the FHS environment.
    dontFixup = true;
    installPhase = ''
      runHook preInstall
      mkdir -p $out/opt/ting-en
      # The deb's only opt/ entry is the CJK-named app directory (每日英语听力).
      cp -r opt/*/. $out/opt/ting-en/
      cp -r usr/share $out/share
      rm -rf $out/share/doc
      runHook postInstall
    '';
  };
in
buildFHSEnv {
  inherit pname version;
  targetPkgs =
    pkgs: with pkgs; [
      alsa-lib
      at-spi2-atk
      at-spi2-core
      cairo
      cups
      dbus
      expat
      fontconfig
      freetype
      gdk-pixbuf
      glib
      gtk3
      libdrm
      libgbm
      libGL
      libnotify
      libpulseaudio
      libsecret
      libuuid
      libxkbcommon
      libx11
      libxcb
      libxcomposite
      libxcursor
      libxdamage
      libxext
      libxfixes
      libxi
      libxrandr
      libxrender
      libxscrnsaver
      libxshmfence
      libxtst
      nspr
      nss
      pango
      systemd
      zlib
    ];
  # The Chromium sandbox needs a setuid helper, which the store cannot hold.
  runScript = "${unwrapped}/opt/ting-en/ting_en --no-sandbox --ozone-platform-hint=auto --enable-features=WaylandWindowDecorations";
  extraInstallCommands = ''
    install -Dm644 ${unwrapped}/share/applications/ting_en.desktop $out/share/applications/ting_en.desktop
    sed -i 's|^Exec=.*|Exec=${pname} %U|' $out/share/applications/ting_en.desktop
    cp -r ${unwrapped}/share/icons $out/share/icons
  '';
  meta = {
    description = "Daily English Listening (每日英语听力) by Eusoft";
    homepage = "https://www.eudic.net/v4/en/app/ting";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
  };
}
