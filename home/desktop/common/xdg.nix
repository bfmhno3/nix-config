{ config, lib, ... }:
let
  cfg = config.myHome.desktop.common.xdg;
  inherit (config.myHome) apps dev;
  associate =
    enabled: desktop: types:
    lib.optionalAttrs enabled (lib.genAttrs types (_: [ desktop ]));
in
{
  options.myHome.desktop.common.xdg.enable =
    lib.mkEnableOption "XDG user directories and MIME associations";
  config = lib.mkIf cfg.enable {
    xdg = {
      userDirs.enable = true;
      mimeApps = {
        enable = true;
        defaultApplications =
          # Keep web links in Chrome even when desktop clients claim HTTP and HTTPS.
          associate apps.productivity.enable "google-chrome.desktop" [
            "text/html"
            "x-scheme-handler/http"
            "x-scheme-handler/https"
          ]
          // associate apps.viewer.enable "org.pwmt.zathura.desktop" [ "application/pdf" ]
          // associate apps.luciole.enable "dev.noctalia.luciole.desktop" [
            "inode/directory"
            "application/zip"
            "application/x-tar"
            "application/x-7z-compressed"
            "application/vnd.rar"
            "application/x-rar"
            "application/x-rar-compressed"
            "application/x-compressed-tar"
            "application/x-bzip2-compressed-tar"
            "application/x-xz-compressed-tar"
            "application/x-zstd-compressed-tar"
            "application/gzip"
            "application/x-bzip2"
            "application/x-xz"
            "application/zstd"
          ]
          // associate apps.viewer.enable "org.gnome.Loupe.desktop" [
            "image/png"
            "image/jpeg"
            "image/gif"
            "image/webp"
            "image/bmp"
            "image/tiff"
            "image/svg+xml"
            "image/avif"
            "image/heif"
            "image/jxl"
            "image/vnd.microsoft.icon"
            "image/x-icon"
          ]
          // associate apps.media.enable "mpv.desktop" [
            "video/mp4"
            "video/matroska"
            "video/x-matroska"
            "video/webm"
            "video/quicktime"
            "video/vnd.avi"
            "video/x-msvideo"
            "video/x-flv"
            "video/mpeg"
            "video/ogg"
            "video/3gpp"
            "audio/mpeg"
            "audio/flac"
            "audio/ogg"
            "audio/vnd.wave"
            "audio/wav"
            "audio/x-wav"
            "audio/mp4"
            "audio/aac"
            "audio/x-opus+ogg"
          ]
          // associate dev.vscode.enable "code.desktop" [
            "text/plain"
            "text/x-csrc"
            "text/x-chdr"
            "text/x-c++src"
            "text/x-c++hdr"
            "text/x-python"
            "text/rust"
            "text/x-go"
            "text/x-java"
            "text/javascript"
            "application/json"
            "application/xml"
            "text/xml"
            "application/yaml"
            "application/x-yaml"
            "application/toml"
            "text/x-shellscript"
            "application/x-shellscript"
            "text/x-cmake"
            "text/x-makefile"
            "text/x-log"
            "text/x-nix"
          ]
          // associate apps.productivity.enable "typora.desktop" [
            "text/markdown"
            "text/x-markdown"
          ]
          // associate apps.onlyoffice.enable "onlyoffice-desktopeditors.desktop" [
            "application/msword"
            "application/vnd.ms-excel"
            "application/vnd.ms-powerpoint"
            "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
            "application/vnd.openxmlformats-officedocument.presentationml.presentation"
            "application/vnd.oasis.opendocument.text"
            "application/vnd.oasis.opendocument.spreadsheet"
            "application/vnd.oasis.opendocument.presentation"
            "text/csv"
          ]
          // associate apps.learning.enable "com.github.johnfactotum.Foliate.desktop" [
            "application/epub+zip"
            "application/x-mobipocket-ebook"
            "application/x-fictionbook+xml"
          ];
      };
    };
    xdg.configFile."user-dirs.dirs".force = true;
    xdg.configFile."mimeapps.list".force = true;
    xdg.dataFile."applications/mimeapps.list".force = true;
  };
}
