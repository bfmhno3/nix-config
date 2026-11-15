{
  lib,
  stdenvNoCC,
  fetchurl,
}:
let
  simsun = fetchurl {
    url = "https://raw.githubusercontent.com/streetsamurai00mi/ttf-ms-win10/417eb232e8d037964971ae2690560a7b12e5f0d4/simsun.ttc";
    hash = "sha256-LjzJ29eHyCf3NJbwFjO7pDDhXF201PbtmTg4bqAfAXE=";
  };
  simsunb = fetchurl {
    url = "https://raw.githubusercontent.com/streetsamurai00mi/ttf-ms-win10/417eb232e8d037964971ae2690560a7b12e5f0d4/simsunb.ttf";
    hash = "sha256-XxL5XgL9GHufRtYjyamsrFgwv1I5uSk4pKjeAjfclDA=";
  };
  simhei = fetchurl {
    url = "https://raw.githubusercontent.com/chillcicada/ttf-ms-win10-sc-sup/f5d2ef2c84e8979b322563a53ea3adb5ab995176/simhei.ttf";
    hash = "sha256-NWSVubj747iBjY6oYC6eKL+UrEE018bCzDwzY57TZxg=";
  };
  simkai = fetchurl {
    url = "https://raw.githubusercontent.com/chillcicada/ttf-ms-win10-sc-sup/f5d2ef2c84e8979b322563a53ea3adb5ab995176/simkai.ttf";
    hash = "sha256-pqz2mnpuiky6AUJmA27KhilWADjMUHg/RpF3SPq+++U=";
  };
  simfang = fetchurl {
    url = "https://raw.githubusercontent.com/chillcicada/ttf-ms-win10-sc-sup/f5d2ef2c84e8979b322563a53ea3adb5ab995176/simfang.ttf";
    hash = "sha256-7aNu7N4YsmYn9KvP5cz6rmXaQ+2yxH5+Yxsws6b6ivg=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "windows-chinese-fonts";
  version = "10.0.19042";

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 ${simsun} "$out/share/fonts/truetype/simsun.ttc"
    install -Dm644 ${simsunb} "$out/share/fonts/truetype/simsunb.ttf"
    install -Dm644 ${simhei} "$out/share/fonts/truetype/simhei.ttf"
    install -Dm644 ${simkai} "$out/share/fonts/truetype/simkai.ttf"
    install -Dm644 ${simfang} "$out/share/fonts/truetype/simfang.ttf"
    runHook postInstall
  '';

  meta = {
    description = "Microsoft Windows Simplified Chinese fonts (SimSun, SimHei, KaiTi, FangSong)";
    homepage = "https://learn.microsoft.com/en-us/typography/font-list/simsun";
    license = lib.licenses.unfree;
    platforms = lib.platforms.all;
  };
}
