{
  lib,
  pkgs,
  apps,
}:
let
  inherit (lib.generators) mkLuaInline;
in
{
  apps = import ./apps.nix { inherit lib pkgs; };
  settings =
    import ./settings.nix { inherit lib; }
    // import ./rules.nix
    // {
      workspace_in_group._var = mkLuaInline ''
        function(i)
          return math.floor((hl.get_active_workspace().id - 1) / 10) * 10 + i
        end'';
      zoom._var = mkLuaInline ''
        function(value)
          local factor = hl.get_config("cursor:zoom_factor") + value
          hl.config({ cursor = { zoom_factor = math.max(1.0, math.min(3.0, factor)) } })
        end'';
      bind = import ./binds.nix { inherit lib apps; };
      on = [
        {
          _args = [
            "hyprland.start"
            (mkLuaInline ''function() hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24") end'')
          ];
        }
      ];
    };
  submaps.virtual-machine.settings.bind = [
    {
      _args = [
        "SUPER + ALT + F1"
        (mkLuaInline ''
          function()
            if hl.get_current_submap() == "virtual-machine" then
              hl.dispatch(hl.dsp.exec_cmd("notify-send 'Exited Virtual Machine submap' 'Keybinds re-enabled' -a 'Hyprland'"))
              hl.dispatch(hl.dsp.submap("reset"))
            else
              hl.dispatch(hl.dsp.exec_cmd("notify-send 'Entered Virtual Machine submap' 'Keybinds disabled. hit SUPER+ALT+F1 to escape' -a 'Hyprland'"))
              hl.dispatch(hl.dsp.submap("virtual-machine"))
            end
          end'')
        { submap_universal = true; }
      ];
    }
  ];
  packages = [ pkgs.bibata-cursors ];
}
