let
  capsuleGroup = id: members: {
    inherit id members;
    accordion = false;
    accordion_direction = "end";
    border = "outline_variant";
    enabled = true;
    fill = "surface_container";
    foreground = "secondary";
    opacity = 0.79;
    padding = 10.0;
    radius = 80.0;
    widget_spacing = 12;
  };
in
{
  audio.enable_overdrive = true;
  backdrop = {
    blur_intensity = 0.69;
    tint_intensity = 0.0;
  };
  bar = {
    order = [ "bar" ];
    bar = {
      background_opacity = 0.0;
      border_width = 0.0;
      capsule = true;
      capsule_border = "outline_variant";
      capsule_foreground = "secondary";
      capsule_opacity = 0.79;
      capsule_padding = 10.0;
      capsule_radius = 80;
      capsule_thickness = 0.96;
      enabled = true;
      panel_overlap = 12;
      font_family = "JetBrains Mono";
      font_weight = 600;
      margin_ends = 14;
      margin_edge = 10;
      scale = 1.1;
      shadow = false;
      end = [
        "privacy"
        "network"
        "bluetooth"
        "media"
        "volume"
        "tray"
        "notifications"
        "battery"
        "session"
      ];
      center = [ "clock" ];
      start = [
        "launcher"
        "workspaces"
        "group:g1"
        "group:g2"
      ];
      thickness = 36;
      capsule_group = [
        (capsuleGroup "g1" [
          "sysmon"
          "ram"
          "gpu"
        ])
        (capsuleGroup "g2" [
          "network_tx"
          "network_rx"
        ])
      ];
    };
  };
  brightness.enable_ddcutil = false;
  desktop_widgets = {
    schema_version = 2;
    widget_order = [ "desktop-widget-0000000000000003" ];
    grid = {
      cell_size = 16;
      major_interval = 4;
      visible = false;
    };
    widget.desktop-widget-0000000000000003 = {
      box_height = 0.0;
      box_width = 0.0;
      cx = 1280.0;
      cy = 720.0;
      rotation = 0.0;
      type = "fancy_audio_visualizer";
      settings = {
        background = false;
        visualization_mode = "wave_rings";
      };
    };
  };
  dock = {
    auto_hide = false;
    enabled = true;
    margin_edge = 10;
    radius = 20;
    reserve_space = false;
    show_dots = true;
    smart_auto_hide = true;
  };
  idle = {
    behavior_order = [
      "lock"
      "screen-off"
      "lock-and-suspend"
    ];
    behavior = {
      lock = {
        action = "lock";
        enabled = true;
        timeout = 300.0;
      };
      lock-and-suspend = {
        action = "lock_and_suspend";
        enabled = true;
        timeout = 900.0;
      };
      screen-off = {
        action = "screen_off";
        enabled = true;
        timeout = 360.0;
      };
    };
  };
  hot_corners = {
    enabled = true;
    bottom_right.action = "window_switcher";
  };
  lockscreen_widgets = {
    enabled = false;
    schema_version = 2;
    widget_order = [ ];
    grid = {
      cell_size = 16;
      major_interval = 4;
      visible = true;
    };
  };
  location.custom_schedule = false;
  nightlight = {
    enabled = false;
    temperature_day = 6500;
    temperature_night = 5500;
  };
  osd = {
    background_opacity = 0.85;
    offset_y = 20;
    position = "bottom_center";
    scale = 0.9;
    kinds = {
      media = false;
      nightlight = false;
    };
  };
  shell = {
    font_family = "Noto Sans CJK SC";
    polkit_agent = true;
    settings_show_advanced = true;
    greeter_sync = {
      auto_sync = true;
      privilege_command = "pkexec";
    };
    panel = {
      control_center_placement = "floating";
      control_center_position = "top_right";
      session_placement = "floating";
      session_position = "center";
      transparency_mode = "soft";
      wallpaper_placement = "floating";
      wallpaper_position = "center";
    };
    session.actions = [
      {
        action = "lock";
        countdown_seconds = 0.0;
        enabled = true;
        shortcut = "1";
        variant = "default";
      }
      {
        action = "logout";
        countdown_seconds = 0.0;
        enabled = true;
        shortcut = "2";
        variant = "default";
      }
      {
        action = "lock_and_suspend";
        countdown_seconds = 0.0;
        enabled = true;
        shortcut = "3";
        variant = "default";
      }
      {
        action = "reboot";
        countdown_seconds = 0.0;
        enabled = true;
        shortcut = "4";
        variant = "default";
      }
      {
        action = "shutdown";
        countdown_seconds = 0.0;
        enabled = true;
        shortcut = "5";
        variant = "destructive";
      }
      {
        action = "command";
        command = "notify-send 'Noctalia' 'Custom session entry'";
        countdown_seconds = 0.0;
        enabled = false;
        variant = "default";
      }
    ];
  };
  theme = {
    builtin = "Ayu";
    community_palette = "One Dark Two";
    mode = "auto";
    source = "wallpaper";
    wallpaper_scheme = "m3-content";
  };
  wallpaper.fill_mode = "crop";
  widget = {
    active_window.min_length = 0;
    clock.format = "{:%m/%d/%y %H:%M}";
    media = {
      hide_when_no_media = true;
      max_length = 170;
    };
    privacy.hide_inactive = true;
    tray = {
      detached_panel = true;
      drawer = true;
    };
    ram = {
      show_glyph = false;
      visualization = "none";
    };
    sysmon = {
      glyph = "cpu";
      visualization = "gauge";
    };
    gpu = {
      type = "sysmon";
      stat = "gpu_usage";
      visualization = "gauge";
    };
  };
}
