{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.apps.onlyoffice;
  # ONLYOFFICE's X11 shell draws its own 26px window shadow and publishes that
  # margin through _NET_FRAME_EXTENTS. xwayland-satellite claims _NET_WM_CM_S0,
  # so ONLYOFFICE takes the custom-frame path, but neither xwayland-satellite
  # nor niri applies frame extents, which leaves the transparent margin inside
  # the window. --system-title-bar drops the custom frame and its shadow margin.
  # niri draws no server-side decorations, so niri's binds own close, maximize,
  # and fullscreen.
  # ONLYOFFICE enumerates fonts by scanning /usr/share/fonts and
  # $XDG_DATA_HOME/fonts, and does not follow symlinks. NixOS registers fonts
  # only through fontconfig, so they are invisible to ONLYOFFICE. Copy real
  # font files into the user font directory at launch.
  launcher = pkgs.writeShellScript "onlyoffice-desktopeditors" ''
    font_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/fonts"
    ${pkgs.coreutils}/bin/mkdir -p "$font_dir"
    for dir in \
      ${pkgs.corefonts}/share/fonts/truetype \
      ${pkgs.vista-fonts}/share/fonts/truetype \
      ${pkgs.vista-fonts-chs}/share/fonts/truetype \
      ${pkgs.windows-chinese-fonts}/share/fonts/truetype; do
      for font in "$dir"/*.ttf "$dir"/*.ttc "$dir"/*.otf; do
        [ -e "$font" ] || continue
        [ -e "$font_dir/''${font##*/}" ] || ${pkgs.coreutils}/bin/cp "$font" "$font_dir/"
      done
    done
    exec ${pkgs.unstable.onlyoffice-desktopeditors}/bin/onlyoffice-desktopeditors --system-title-bar "$@"
  '';
  package = pkgs.symlinkJoin {
    name = "onlyoffice-desktopeditors";
    paths = [ pkgs.unstable.onlyoffice-desktopeditors ];
    postBuild = ''
      rm $out/bin/onlyoffice-desktopeditors $out/share/applications/onlyoffice-desktopeditors.desktop
      ln -s ${launcher} $out/bin/onlyoffice-desktopeditors
      substitute ${pkgs.unstable.onlyoffice-desktopeditors}/share/applications/onlyoffice-desktopeditors.desktop $out/share/applications/onlyoffice-desktopeditors.desktop \
        --replace-fail "Exec=${pkgs.unstable.onlyoffice-desktopeditors}/bin/onlyoffice-desktopeditors" "Exec=$out/bin/onlyoffice-desktopeditors"
    '';
  };
in
{
  options.myHome.apps.onlyoffice.enable = lib.mkEnableOption "the ONLYOFFICE desktop editors";

  config = lib.mkIf cfg.enable {
    home.packages = [ package ];
  };
}
