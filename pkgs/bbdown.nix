{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  autoPatchelfHook,
  coreutils,
  ffmpeg,
  icu,
  openssl,
  zlib,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "bbdown";
  version = "1.7.13";

  src = fetchurl {
    url = "https://github.com/aliveranme/BBDown/releases/download/v${finalAttrs.version}/BBDown_v${finalAttrs.version}_linux-x64.zip";
    hash = "sha256-0de3xt5BvBNUTxAkDOgYuogZpqJsR/csIrU6GU46sqg=";
  };

  nativeBuildInputs = [
    unzip
    autoPatchelfHook
  ];
  runtimeDependencies = [
    icu
    (lib.getLib openssl)
    zlib
  ];
  sourceRoot = ".";

  # BBDown stores configuration, login data and downloads beside its executable.
  installPhase = ''
    runHook preInstall
    install -Dm755 BBDown "$out/libexec/BBDown"
    mkdir -p "$out/bin"
    cat > "$out/bin/BBDown" <<EOF
    #!${stdenvNoCC.shell} -e
    export PATH=${
      lib.makeBinPath [
        coreutils
        ffmpeg
      ]
    }:\$PATH
    dir="\''${XDG_DATA_HOME:-\$HOME/.local/share}/BBDown"
    mkdir -pm700 "\$dir"
    install -Cm755 "$out/libexec/BBDown" "\$dir/BBDown"
    exec "\$dir/BBDown" "\$@"
    EOF
    chmod +x "$out/bin/BBDown"
    runHook postInstall
  '';

  meta = {
    description = "Command-line Bilibili downloader";
    homepage = "https://github.com/aliveranme/BBDown";
    license = lib.licenses.mit;
    mainProgram = "BBDown";
    platforms = [ "x86_64-linux" ];
  };
})
