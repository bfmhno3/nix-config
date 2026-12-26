let
  font = size: "Google Sans Flex,${toString size},-1,5,500,0,0,0,0,0,0,0,0,0,0,1,Medium";
in
{
  darklyrc.Style.WidgetDrawShadow = false;
  dolphinrc = {
    DetailsMode.PreviewSize = 32;
    General = {
      GlobalViewProps = false;
      ShowFullPath = true;
      ShowStatusBar = "FullWidth";
      Version = 202;
    };
    "KFileDialog Settings" = {
      "Places Icons Auto-resize" = false;
      "Places Icons Static Size" = 22;
    };
    MainWindow.MenuBar = "Disabled";
    PreviewSettings.Plugins = "ffmpegthumbnailer,appimagethumbnail,audiothumbnail,avif,blenderthumbnail,comicbookthumbnail,cursorthumbnail,djvuthumbnail,ebookthumbnail,exrthumbnail,directorythumbnail,fontthumbnail,heif,imagethumbnail,jpegthumbnail,jxl,kraorathumbnail,windowsexethumbnail,windowsimagethumbnail,mobithumbnail,opendocumentthumbnail,gsthumbnail,rawthumbnail,librsvg,svgthumbnail,ffmpegthumbs,gdk-pixbuf-thumbnailer,gsf-office";
  };
  kdeglobals = {
    General = {
      XftHintStyle = "hintslight";
      XftSubPixel = "none";
      TerminalApplication = "kitty -1";
      fixed = "Maple Mono NF CN,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1";
      font = font 11;
      menuFont = font 10;
      smallestReadableFont = font 9;
      toolBarFont = font 10;
    };
    Icons.Theme = "breeze-dark";
    KDE.widgetStyle = "Darkly";
    "KFileDialog Settings" = {
      "Allow Expansion" = false;
      "Automatically select filename extension" = true;
      "Breadcrumb Navigation" = true;
      "Decoration position" = 2;
      "LocationCombo Completionmode" = 5;
      "PathCombo Completionmode" = 5;
      "Show Bookmarks" = false;
      "Show Full Path" = false;
      "Show Inline Previews" = true;
      "Show Preview" = false;
      "Show Speedbar" = true;
      "Show hidden files" = false;
      "Sort by" = "Name";
      "Sort directories first" = true;
      "Sort hidden files last" = false;
      "Sort reversed" = false;
      "Speedbar Width" = 168;
      "View Style" = "Simple";
    };
    Sounds.Theme = "freedesktop";
    WM.activeFont = font 10;
  };
}
