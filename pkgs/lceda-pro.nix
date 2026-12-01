{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  at-spi2-atk,
  cairo,
  cups,
  dbus,
  expat,
  gdk-pixbuf,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libGL,
  libxkbcommon,
  nspr,
  nss,
  pango,
  systemd,
  libX11,
  libXcomposite,
  libXdamage,
  libXext,
  libXfixes,
  libXrandr,
  libxcb,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "lceda-pro";
  version = "4.1.100";

  # Upstream distributes the Electron build only as a zip from its CDN.
  src = fetchurl {
    url = "https://image.lceda.cn/files/lceda-pro-linux-x64-${finalAttrs.version}.zip";
    hash = "sha256-87CyxRCwtIESYVZPhdZuttFHtaSHfLVoawBS3asIpWE=";
  };

  nativeBuildInputs = [
    unzip
    autoPatchelfHook
    makeWrapper
  ];

  # The zip's UTF-8 EULA entry makes unzip fail inside the build sandbox; it
  # is not needed and is the only entry named with non-ASCII bytes.
  unpackPhase = ''
    runHook preUnpack
    unzip -q "$src" -x 'lceda-pro/*.pdf'
    runHook postUnpack
  '';

  buildInputs = [
    alsa-lib
    at-spi2-atk
    cairo
    cups
    dbus
    expat
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libgbm
    libxkbcommon
    nspr
    nss
    pango
    systemd
    libX11
    libXcomposite
    libXdamage
    libXext
    libXfixes
    libXrandr
    libxcb
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/opt $out/bin
    cp -r lceda-pro $out/opt/lceda-pro
    chmod -R u+w $out/opt/lceda-pro
    rm -rf $out/opt/lceda-pro/docs

    # The Chromium sandbox needs a setuid helper, which the store cannot hold.
    # ANGLE dlopens libGL.so.1 from the GPU process instead of linking it.
    makeWrapper $out/opt/lceda-pro/lceda-pro $out/bin/lceda-pro \
      --add-flags "--no-sandbox --gtk-version=3" \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libGL ]}

    install -Dm644 lceda-pro/lceda-pro.dkt $out/share/applications/lceda-pro.desktop
    substituteInPlace $out/share/applications/lceda-pro.desktop \
      --replace-fail "Exec=/opt/apps/lceda-pro/lceda-pro --no-sandbox --gtk-version=3 %f" "Exec=lceda-pro %f" \
      --replace-fail "Icon=/usr/share/icons/hicolor/128x128/apps/lceda-pro.png" "Icon=lceda-pro"

    install -Dm644 lceda-pro.xml $out/share/mime/packages/lceda-pro.xml

    for icon in lceda-pro/icon/icon_*x*.png; do
      size="$(basename "$icon" .png)"
      size="''${size#icon_}"
      install -Dm644 "$icon" "$out/share/icons/hicolor/$size/apps/lceda-pro.png"
      for mime in eprj eprj2 eprj3 epro epro2; do
        install -Dm644 "$icon" "$out/share/icons/hicolor/$size/mimetypes/application-$mime.png"
      done
    done

    install -Dm644 lceda-pro/LCEDA-Distribution-License.txt \
      $out/share/licenses/lceda-pro/LCEDA-Distribution-License.txt

    runHook postInstall
  '';

  meta = {
    description = "LCEDA Pro (嘉立创EDA专业版) electronics design automation suite";
    homepage = "https://pro.lceda.cn/";
    license = lib.licenses.unfreeRedistributable;
    mainProgram = "lceda-pro";
    platforms = [ "x86_64-linux" ];
  };
})
