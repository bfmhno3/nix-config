{
  programs.noctalia.settings = {
    # An empty submit starts face or fingerprint authentication.
    lockscreen.allow_empty_password = true;
    # Reaches the external monitor, which has no kernel backlight.
    brightness.enable_ddcutil = true;
    theme.templates.builtin_ids = [
      "btop"
      "gtk3"
      "gtk4"
      "luciole"
      "niri"
      "qt"
    ];
  };

  myHome = {
    core.enable = true;

    desktop = {
      theme = "ech678/Nyxuri";
      compositors.niri.monitorConfig = builtins.readFile ./monitor.kdl;
      common = {
        theme.enable = true;
        fonts = {
          enable = true;
          cursorSize = 16;
          dpi = 172;
        };
        xdg.enable = true;
        inputMethod.enable = true;
      };
    };

    apps = {
      media.enable = true;
      learning.enable = true;
      utilities.enable = true;
      communication.enable = true;
      qq = {
        enable = true;
        scale = 2;
      };
      wechat = {
        enable = true;
        scale = 2;
      };
      viewer.enable = true;
      remoteDesktop.enable = true;
      productivity.enable = true;
      onlyoffice.enable = true;
      ccSwitch.enable = true;
      misterDownloadManager.enable = true;
      sparkle.enable = false;
      codexDesktop.enable = true;
      zcode.enable = true;
      orca.enable = true;
      luciole.enable = true;
      axolotlLauncher.enable = true;
    };

    dev = {
      tools.enable = true;
      gh.enable = true;
      lazygit.enable = true;
      omp.enable = true;
      uv.enable = true;
      vscode.enable = true;
      gdb.enable = true;
      kimiCode.enable = true;
      codebuddy.enable = true;
      mimoCode.enable = true;
      minimaxCode.enable = true;
      qoderCliCn.enable = true;
      ccusage.enable = true;
      pdfvision.enable = true;
      codex.enable = true;
      claudeCode.enable = true;
      deepseekHarness.enable = true;
      antigravity.enable = true;
      opencode.enable = true;
      qwenCode.enable = true;
    };
  };
}
