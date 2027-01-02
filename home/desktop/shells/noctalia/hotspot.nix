{
  config,
  lib,
  osConfig,
  ...
}:
let
  cfg = config.myHome.desktop.shells.noctalia;
  inherit ((import ../../themes).${cfg.theme}.noctalia.settings) bar;
  # Beside the network widget, or last when a theme has no such widget.
  addHotspotButton =
    widgets:
    let
      network = lib.lists.findFirstIndex (widget: widget == "network") null widgets;
      at = if network == null then lib.length widgets else network + 1;
    in
    lib.take at widgets ++ [ "hotspot" ] ++ lib.drop at widgets;
in
{
  config = lib.mkIf (cfg.enable && osConfig.mySystem.network.hotspot.enable) {
    programs.noctalia.settings = {
      # Overrides the theme default and still yields to host settings.
      bar = lib.genAttrs bar.order (name: {
        end = lib.mkOverride 900 (addHotspotButton bar.${name}.end);
      });
      widget.hotspot.type = lib.mkDefault "nyxuri/hotspot:toggle";
      plugins.enabled = [ "nyxuri/hotspot" ];
    };
    # Noctalia always scans this directory as its local plugin source.
    xdg.dataFile."noctalia/plugins/hotspot".source = ./plugins/hotspot;
  };
}
