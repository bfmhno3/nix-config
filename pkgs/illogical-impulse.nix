{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fprintd,
  illogical-impulse-microtex,
  kde-material-you-colors,
  kdePackages,
  python3,
  sound-theme-freedesktop,
  writeText,
  xkeyboard_config,
}:
let
  python = python3.withPackages (
    ps: with ps; [
      click
      google-auth
      loguru
      materialyoucolor
      numpy
      opencv4
      pillow
      pygobject3
      requests
      tqdm
    ]
  );
  # Upstream scripts source a virtualenv; the Nix environment only needs its PATH.
  # kde-material-you-colors calls plasma-apply-colorscheme from plasma-workspace.
  activate = writeText "illogical-impulse-activate" ''
    _ILLOGICAL_IMPULSE_OLD_PATH="$PATH"
    export PATH="${
      lib.makeBinPath [
        python
        kde-material-you-colors
        kdePackages.plasma-workspace
      ]
    }:$PATH"
    deactivate() {
      export PATH="$_ILLOGICAL_IMPULSE_OLD_PATH"
      unset _ILLOGICAL_IMPULSE_OLD_PATH
      unset -f deactivate
    }
  '';
in
stdenvNoCC.mkDerivation {
  pname = "illogical-impulse";
  version = "0-unstable-2026-12-06";

  src = fetchFromGitHub {
    owner = "end-4";
    repo = "dots-hyprland";
    rev = "cbd6bd02f80547431d0e68b095f1d3ae4aeab201";
    # modules/common/widgets/shapes
    fetchSubmodules = true;
    hash = "sha256-ChdFh2FaLUeMCAyUVfPSJGaUrGWFhyWCivVG6/nz2Cc=";
  };

  patches = [ ../patches/illogical-impulse-nix-store.patch ];

  buildInputs = [ python ];
  dontConfigure = true;
  dontBuild = true;

  postPatch = ''
    ii=dots/.config/quickshell/ii
    substituteInPlace "$ii/services/LatexRenderer.qml" \
      --replace-fail /opt/MicroTeX ${illogical-impulse-microtex}/libexec/MicroTeX
    substituteInPlace "$ii/services/HyprlandXkb.qml" \
      --replace-fail /usr/share/X11 ${xkeyboard_config}/share/X11
    substituteInPlace "$ii/services/Audio.qml" \
      --replace-fail /usr/share/sounds ${sound-theme-freedesktop}/share/sounds
    substituteInPlace "$ii/modules/common/panels/lock/pam/fprintd.conf" \
      --replace-fail pam_fprintd.so ${fprintd}/lib/security/pam_fprintd.so

    grep -rlF ILLOGICAL_IMPULSE_VIRTUAL_ENV "$ii" dots/.config/matugen | while read -r file; do
      sed -i \
        -e '1s|^#!.*ILLOGICAL_IMPULSE_VIRTUAL_ENV.*|#!/usr/bin/env python3|' \
        -e 's|"\?$(eval echo $ILLOGICAL_IMPULSE_VIRTUAL_ENV)/bin/activate"\?|${activate}|' \
        "$file"
      if grep -qF ILLOGICAL_IMPULSE_VIRTUAL_ENV "$file"; then
        echo "unpatched virtualenv reference in $file" >&2
        exit 1
      fi
    done
  '';

  installPhase = ''
    runHook preInstall

    ii="$out/share/quickshell/ii"
    share="$out/share/illogical-impulse"
    mkdir -p "$share" "$out/share/quickshell"
    cp -r dots/.config/quickshell/ii "$ii"
    cp -r dots/.config/hypr/hyprland/scripts/. "$ii/scripts/hyprland"
    rm "$ii/scripts/hyprland/start_geoclue_agent.sh"
    install -m755 -t "$ii/scripts/colors" dots/.config/matugen/templates/kde/kde-material-you-colors-wrapper.sh
    cp -r dots/.config/matugen/templates "$share"
    install -Dm755 -t "$share/hyprlock" dots/.config/hypr/hyprlock/*.sh
    install -Dm644 -t "$share/seeds" \
      dots/.config/hypr/hyprland/colors.lua \
      dots/.config/hypr/hyprlock/colors.conf \
      dots/.config/fuzzel/fuzzel_theme.ini
    install -Dm644 -t "$share/kitty" dots/.config/kitty/{search,scroll_mark}.py
    install -Dm644 -t "$share/konsole" dots/.local/share/kxmlgui5/konsole/sessionui.rc
    install -Dm644 -t "$out/share/icons/hicolor/scalable/apps" dots/.local/share/icons/illogical-impulse.svg
    install -Dm644 -t "$out/share/licenses/illogical-impulse" LICENSE

    runHook postInstall
  '';

  postFixup = ''
    find "$out" -name '*.sh' -print0 | xargs -0 chmod +x
    patchShebangs --host "$out"
  '';

  meta = {
    description = "Illogical Impulse Quickshell desktop shell and its templates";
    homepage = "https://github.com/end-4/dots-hyprland";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
