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
