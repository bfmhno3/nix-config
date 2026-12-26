{
  layer = [
    {
      match = [ { namespace = "^noctalia-wallpaper*"; } ];
      place-within-backdrop = true;
    }
    {
      match = [ { namespace = "^noctalia-bar-bar$"; } ];
      opacity = 1.0;
      geometry-corner-radius = 0;
      shadow.off = { };
      background-effect.blur = false;
    }
  ];
  window = [
    {
      match = [ { app-id = "^dev\\.noctalia\\.Noctalia$"; } ];
      open-floating = true;
      default-column-width.proportion = 0.65;
      default-window-height.proportion = 0.75;
    }
    {
      match = [ { app-id = "^org\\.wezfurlong\\.wezterm$"; } ];
      default-column-width = { };
    }
    {
      match = [
        { app-id = "^gnome-control-center$"; }
        { app-id = "^pavucontrol$"; }
        { app-id = "^nm-connection-editor$"; }
      ];
      default-column-width.proportion = 0.5;
      open-floating = false;
    }
    {
      match = [
        { app-id = "^org\\.gnome\\.Calculator$"; }
        { app-id = "^gnome-calculator$"; }
        { app-id = "^galculator$"; }
        { app-id = "^blueman-manager$"; }
        { app-id = "^xdg-desktop-portal-(gnome|gtk)$"; }
        { app-id = "^dev\\.noctalia\\.luciole-chooser$"; }
      ];
      open-floating = true;
    }
    {
      match = [
        {
          app-id = "^steam$";
          title = "^notificationtoasts_\\d+_desktop$";
        }
      ];
      default-floating-position._props = {
        x = 10;
        y = 10;
        relative-to = "bottom-right";
      };
      open-focused = false;
    }
    {
      match = [ { app-id = "zoom"; } ];
      open-floating = true;
    }
    {
      match = [ { app-id = "wine"; } ];
      open-floating = true;
      default-column-width.proportion = 1.0;
      draw-border-with-background = false;
    }
    {
      match = [
        {
          app-id = "(?i)^explorer\\.exe$";
          title = "^$";
        }
        {
          app-id = "(?i)^explorer\\.exe$";
          title = "(?i)^Wine System Tray$";
        }
        {
          app-id = "(?i)^explorer\\.exe$";
          title = "^Wine$";
        }
        { app-id = "(?i)^(wineboot|services)\\.exe$"; }
        { title = "(?i)^Wine System Tray$"; }
      ];
      open-floating = true;
      open-focused = false;
      opacity = 0.0;
      default-floating-position._props = {
        x = -9999;
        y = -9999;
      };
      shadow.off = { };
    }
    {
      match = [ { app-id = "org.pwmt.zathura"; } ];
      opacity = 0.8;
      background-effect.blur = true;
    }
    {
      match = [ { app-id = "codium"; } ];
      opacity = 0.85;
      background-effect.blur = true;
    }
    {
      match = [ { app-id = "steam"; } ];
      opacity = 0.9;
      background-effect.blur = true;
    }
    {
      match = [ { app-id = "obsidian"; } ];
      opacity = 0.9;
      background-effect.blur = true;
    }
    {
      match = [ { app-id = "app.zen_browser.zen"; } ];
      draw-border-with-background = false;
      background-effect.blur = true;
    }
    {
      match = [
        { app-id = "^(firefox.*|org\\.mozilla\\.firefox)$"; }
        {
          app-id = "^(google-chrome.*|chrome|chromium.*|com\\.google\\.Chrome|org\\.chromium\\.Chromium)$";
        }
        { app-id = "^(brave.*|com\\.brave\\.Browser|microsoft-edge.*|edge|com\\.microsoft\\.Edge)$"; }
        { app-id = "^(zen.*|app\\.zen_browser\\.zen)$"; }
        { app-id = "^(vivaldi.*|opera.*|thorium.*|floorp.*|waterfox.*|librewolf.*)$"; }
        {
          app-id = "^(org\\.gnome\\.Epiphany.*|epiphany|falkon.*|nyxt.*|qutebrowser.*|ladybird.*|midori.*|tor-browser.*)$";
        }
      ];
      variable-refresh-rate = true;
    }
    {
      match = [
        { app-id = "^org\\.gnome\\.Nautilus$"; }
        { app-id = "^nautilus$"; }
        { app-id = "^dev\\.noctalia\\.luciole$"; }
      ];
      open-floating = true;
      default-column-width.proportion = 0.4;
      default-window-height.proportion = 0.44;
      draw-border-with-background = false;
      background-effect.blur = true;
    }
    {
      match = [
        { app-id = "^steam_app_.*"; }
        { app-id = "^(gamescope|com\\.valvesoftware\\.Steam\\.Utility\\.gamescope)$"; }
        {
          app-id = "^org\\.(duckstation\\.DuckStation|ppsspp\\.PPSSPP|libretro\\.RetroArch|DolphinEmu\\.dolphin-emu|citra_emu\\.citra|azahar_emu\\.Azahar|desmume\\.DeSmuME|wesnoth\\.Wesnoth)$";
        }
        {
          app-id = "^net\\.(pcsx2\\.PCSX2|rpcs3\\.RPCS3|shadps4\\.shadPS4|kuribo64\\.melonDS|veloren\\.veloren)$";
        }
        { app-id = "^io\\.(mgba\\.mGBA|openrct2\\.OpenRCT2|anuke\\.Mindustry)$"; }
        {
          app-id = "^io\\.github\\.(simple64\\.simple64|lime3ds\\.Lime3DS|ryubing\\.Ryujinx|streetpea\\.Chiaki4deck)$";
        }
        {
          app-id = "^(info\\.cemu\\.Cemu|app\\.xemu\\.xemu|com\\.fightcade\\.Fightcade2|com\\.mamedev\\.MAME|com\\.wildfiregames\\.0ad|dev\\.goats\\.xivlauncher|com\\.github\\.Anuken\\.Mindustry|org\\.openmw\\.OpenMW|org\\.openttd\\.OpenTTD|org\\.cataclysmdda\\.CataclysmDDA)$";
        }
        {
          app-id = "^(duckstation-(qt|nogui)|pcsx2(-qt)?|rpcs3|shadps4|PPSSPP(Qt|SDL)|Vita3K|Ryujinx|suyu|sudachi|torzu|yuzu|cemu|dolphin-emu|lime3ds|citra(-qt)?|melonDS|mgba(-qt)?|simple64-gui|RMG|xemu|retroarch|mame|ggpofba|fbneo|snes9x)$";
        }
        {
          app-id = "^((genshinimpact|yuanshen|starrail|zenlesszonezero|client-win64-shipping|wuthering waves|endfield|ffxiv_dx11|ffxiv|wow|wowclassic|league of legends|pathofexile|pathofexile_x64|pathofexile2|warframe\\.x64|r5apex|overwatch|marvelrivals|deadlock|project8)\\.exe)$";
        }
        { app-id = "^(cs2|dota2)$"; }
        { app-id = "^wine$"; }
        {
          app-id = "^(net-minecraft-client-main-Main|Minecraft.*|factorio|RimWorldLinux|Terraria\\.bin\\.x86_64|StardewValley\\.bin\\.x86_64|Hollow_Knight\\.x86_64|deadcells|Celeste|victoria3|hoi4|ck3|stellaris|eu4|openmw|openra-(ra|cnc|d2k)|openrct2|openttd|spring|Beyond-All-Reason|mindustry|pyrogenesis|veloren-voxygen|cataclysm-tiles|wesnoth)$";
        }
        {
          app-id = "^((RimWorldWin64|Balatro|noita|noita_dev|Hades|Hades2|xenia|xenia_canary|Cemu)\\.exe)$";
        }
        {
          app-id = "^(com\\.moonlight_stream\\.Moonlight|moonlight|chiaki|chiaki-ng|com\\.parsecgaming\\.parsec|parsecd)$";
        }
        { title = "^Minecraft [0-9]+\\.[0-9]+(\\.[0-9]+)?.*$"; }
        { title = "^Steam Big Picture Mode$"; }
        {
          title = "(?i)genshin impact|zenless zone zero|honkai: star rail|wuthering waves|minecraft|victoria 3|endfield";
        }
      ];
      exclude = [
        { app-id = "^(firefox.*|org\\.mozilla\\.firefox)$"; }
        {
          app-id = "^(google-chrome.*|chrome|chromium.*|com\\.google\\.Chrome|org\\.chromium\\.Chromium)$";
        }
        { app-id = "^(brave.*|com\\.brave\\.Browser|microsoft-edge.*|edge|com\\.microsoft\\.Edge)$"; }
        { app-id = "^(zen.*|app\\.zen_browser\\.zen)$"; }
        { app-id = "^(vivaldi.*|opera.*|thorium.*|floorp.*|waterfox.*|librewolf.*)$"; }
        {
          app-id = "^(org\\.gnome\\.Epiphany.*|epiphany|falkon.*|nyxt.*|qutebrowser.*|ladybird.*|midori.*|tor-browser.*)$";
        }
        {
          app-id = "^(WeChat|QQ|wps|wpscloudsvr|notepad|winword|excel|powerpnt|dingtalk|AliWangWang|Foxmail|Feishu)\\.exe$";
        }
        {
          app-id = "^(heroic|lutris|com\\.usebottles\\.bottles|org\\.prismlauncher\\.PrismLauncher|com\\.lunarclient\\.LunarClient)$";
        }
        { app-id = "^(openmw-launcher|dowser\\.exe|Battle\\.net\\.exe|LeagueClientUx\\.exe)$"; }
      ];
      variable-refresh-rate = true;
      opacity = 1.0;
      background-effect.blur = false;
      geometry-corner-radius = 0;
      clip-to-geometry = false;
      draw-border-with-background = false;
      shadow.off = { };
    }
    {
      match = [ { title = "(画中画|Picture-in-Picture)"; } ];
      open-floating = true;
      opacity = 1.0;
      default-column-width = { };
      default-window-height = { };
      default-floating-position._props = {
        x = 20;
        y = 20;
        relative-to = "bottom-right";
      };
    }
    {
      match = [
        { app-id = "org.kde.kdenlive"; }
        { app-id = "mpv"; }
        { app-id = "kazumi"; }
        { app-id = "celluloid"; }
        { app-id = "virt-manager"; }
      ];
      opacity = 1.0;
    }
    {
      match = [
        { title = "(图像查看器|图片查看器|Image Viewer|图片和视频|Image and Video Viewer|视频播放器|Video Player|Videos)"; }
        { title = "图片查看器"; }
        { title = "图像查看器"; }
        { app-id = "org.gnome.Loupe"; }
        { app-id = "org.gnome.eog"; }
        { app-id = "org.gnome.Totem"; }
        { app-id = "org.gnome.Photos"; }
      ];
      open-floating = true;
      opacity = 1.0;
      default-column-width.proportion = 0.65;
      default-window-height.proportion = 0.7;
      min-width = 1100;
      min-height = 750;
    }
    {
      match = [
        {
          app-id = "steam";
          title = "Friends List";
        }
        {
          app-id = "steam";
          title = "好友列表";
        }
      ];
      default-column-width.proportion = 0.2;
    }
    {
      match = [
        {
          app-id = "QQ";
          title = "资料卡";
        }
        {
          app-id = "QQ";
          title = "天气";
        }
      ];
      open-focused = false;
    }
    {
      match = [
        {
          app-id = "QQ";
          title = "群聊的聊天记录";
        }
      ];
      open-floating = true;
    }
    {
      match = [
        {
          app-id = "QQ";
          title = "图片查看器";
        }
      ];
      open-floating = true;
      default-column-width.proportion = 0.65;
      default-window-height.proportion = 0.7;
      min-width = 1100;
      min-height = 750;
    }
    {
      match = [ { app-id = "imv"; } ];
      open-floating = true;
      default-column-width.proportion = 0.65;
      default-window-height.proportion = 0.7;
      min-width = 1100;
      min-height = 750;
    }
    {
      match = [ { app-id = "io.ente.auth"; } ];
      open-floating = true;
      default-column-width.fixed = 532;
      default-window-height.fixed = 925;
    }
    {
      match = [ { app-id = "io.missioncenter.MissionCenter"; } ];
      open-floating = true;
      default-column-width.proportion = 0.65;
      default-window-height.proportion = 0.7;
    }
    {
      match = [ { app-id = "^scratchpad$"; } ];
      open-floating = true;
      default-floating-position._props = {
        x = 0;
        y = 40;
        relative-to = "top";
      };
      default-column-width.proportion = 0.5;
      default-window-height.proportion = 0.45;
    }
  ];
}
