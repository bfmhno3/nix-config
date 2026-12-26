{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.hyprland.components.quickshell;
  inherit (config.myHome.desktop.hyprland.components.hyprland) apps;
  theme = "end-4/dots-hyprland";
  json = pkgs.formats.json { };
  declaredSettings = json.generate "illogical-impulse-settings.json" cfg.settings;
  settingsFile = "${config.xdg.configHome}/illogical-impulse/config.json";
  generated = "${config.xdg.stateHome}/quickshell/user/generated";
  exec = command: "hl.exec_cmd(${lib.generators.toLua { } command})";
  watchClipboard =
    type:
    exec "wl-paste --type ${type} --watch bash -c 'cliphist store && qs -c ii ipc call cliphistService update'";

  featurePackages = with pkgs; {
    audio = [
      cava
      easyeffects
      ffmpeg
      lxqt.pavucontrol-qt
      playerctl
      pulseaudio
      wireplumber
    ];
    backlight = [
      brightnessctl
      ddcutil
    ];
    bluetooth = [ kdePackages.bluedevil ];
    network = [
      networkmanager
      kdePackages.plasma-nm
    ];
    screenCapture = [
      grim
      hyprshot
      imagemagick
      slurp
      swappy
      # OCR runs every installed language, so the full set is slow.
      (tesseract.override {
        enableLanguages = [
          "eng"
          "chi_sim"
        ];
      })
    ];
    screenRecording = [
      pulseaudio
      slurp
      wf-recorder
    ];
    onScreenKeyboard = [ wtype ];
    musicRecognition = [
      pulseaudio
      songrec
    ];
    translation = [ translate-shell ];
    wallpaper = [
      ffmpeg
      imagemagick
      mpv
      mpvpaper
    ];
  };
in
{
  options.myHome.desktop.hyprland.components.quickshell = {
    enable = lib.mkEnableOption "Illogical Impulse Quickshell desktop shell";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
    settings = lib.mkOption {
      inherit (json) type;
      default = { };
      description = "Illogical Impulse settings merged over the values saved by its settings UI on every activation";
    };
    features = lib.mapAttrs (
      name: _:
      lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to install the programs behind the ${name} feature; its UI is controlled through settings";
      }
    ) featurePackages;
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    programs.quickshell = {
      enable = true;
      package = pkgs.illogical-impulse-quickshell;
      configs.ii = "${pkgs.illogical-impulse}/share/quickshell/ii";
    };
    # Started by the compositor: a systemd restart would drop the lock screen and kill the applications launched from the shell.
    wayland.windowManager.hyprland.settings.on = [
      {
        _args = [
          "hyprland.start"
          (lib.generators.mkLuaInline ''
            function()
              ${exec "gnome-keyring-daemon --start --components=secrets"}
              ${exec "qs -c ii"}
              ${watchClipboard "text"}
              ${watchClipboard "image"}
              ${lib.optionalString cfg.features.audio (exec "easyeffects --hide-window --service-mode")}
              ${lib.optionalString cfg.features.wallpaper (
                exec "bash ${generated}/hypr/scripts/__restore_video_wallpaper.sh"
              )}
            end'')
        ];
      }
    ];

    myHome.desktop.hyprland.components.quickshell.settings = {
      appearance.fonts = {
        monospace = lib.mkDefault "Maple Mono NF CN";
        iconNerd = lib.mkDefault "Maple Mono NF CN";
      };
      apps.volumeMixer = lib.mkDefault apps.volumeMixer;
    };
    # The shell and switchwall.sh write this file, so Home Manager cannot link it.
    home.activation.mergeIllogicalImpulseSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [[ -v DRY_RUN ]]; then
        echo 'Would run mergeIllogicalImpulseSettings'
      else
        (
          mkdir -p "$(dirname ${settingsFile})"
          [[ -s ${settingsFile} ]] || echo '{}' > ${settingsFile}
          tmp="$(mktemp ${settingsFile}.XXXXXX)"
          trap 'rm -f "$tmp"' EXIT
          ${lib.getExe pkgs.jq} -s '.[0] * .[1]' ${settingsFile} ${declaredSettings} > "$tmp"
          chmod --reference=${settingsFile} "$tmp"
          mv "$tmp" ${settingsFile}
        )
      fi
    '';

    fonts.fontconfig = {
      enable = lib.mkDefault true;
      subpixelRendering = lib.mkDefault "none";
    };

    home.packages =
      (with pkgs; [
        illogical-impulse
        bc
        cliphist
        curl
        file
        glib
        gnome-keyring
        hyprpicker
        hyprsunset
        jq
        kdePackages.kdialog
        libnotify
        libqalculate
        libsecret
        procps
        psmisc
        upower
        wl-clipboard
        xdg-user-dirs
        xdg-utils

        google-sans-flex
        (google-fonts.override {
          fonts = [
            "Readex Pro"
            "Space Grotesk"
          ];
        })
        material-symbols
        rubik
        twemoji-color-font
      ])
      ++ lib.concatLists (lib.mapAttrsToList (name: lib.optionals cfg.features.${name}) featurePackages);
  };
}
