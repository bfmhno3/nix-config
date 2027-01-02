{ lib }:
let
  inherit (lib.generators) mkLuaInline toLua;
  lua = toLua { multiline = false; };
  call = name: args: mkLuaInline "hl.dsp.${name}(${lib.concatMapStringsSep ", " lua args})";
  bindWith = options: keys: action: {
    _args = [
      keys
      action
      options
    ];
  };
in
{
  inherit lua call bindWith;
  exec = command: call "exec_cmd" [ command ];
  bind = keys: action: {
    _args = [
      keys
      action
    ];
  };
  described = description: bindWith { inherit description; };
  locked = {
    locked = true;
  };
}
