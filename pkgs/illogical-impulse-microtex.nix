{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  fontconfig,
  freetype,
  gtkmm3,
  gtksourceview3,
  gtksourceviewmm,
  cairomm_1_0,
  tinyxml2,
}:
stdenv.mkDerivation {
  pname = "illogical-impulse-microtex";
  version = "r494-0e3707f";

  src = fetchFromGitHub {
    owner = "end-4";
    repo = "MicroTeX";
    rev = "0e3707f6dafebb121d98b53c64364d16fefe481d";
    hash = "sha256-U6zqh+VqoLtlE0IwgfwjY9zt8e5/2R3cqf5fWXwoIi0=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    fontconfig
    freetype
    gtkmm3
    gtksourceview3
    gtksourceviewmm
    cairomm_1_0
    tinyxml2
  ];

  # FcFreeTypeQuery is not reachable through fontconfig.h alone.
  postPatch = ''
      substituteInPlace src/platform/cairo/graphic_cairo.cpp \
        --replace-fail '#include <fontconfig/fontconfig.h>' \
        '#include <fontconfig/fontconfig.h>
    #include <fontconfig/fcfreetype.h>'
      substituteInPlace CMakeLists.txt \
        --replace-fail 'PkgConfig::GSVMM' \
        'PkgConfig::GSVMM PkgConfig::GTKMM PkgConfig::CairoMM'
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 LaTeX "$out/libexec/MicroTeX/LaTeX"
    cp -r res "$out/libexec/MicroTeX/res"
    mkdir -p "$out/bin"
    ln -s ../libexec/MicroTeX/LaTeX "$out/bin/LaTeX"
    runHook postInstall
  '';

  meta = {
    description = "MicroTeX renderer for Illogical Impulse";
    homepage = "https://github.com/end-4/MicroTeX";
    license = lib.licenses.mit;
    mainProgram = "LaTeX";
    platforms = lib.platforms.linux;
  };
}
