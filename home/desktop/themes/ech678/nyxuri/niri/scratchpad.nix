{ lib, pkgs }:
lib.getExe (
  pkgs.writeShellApplication {
    name = "nyxuri-scratchpad";
    runtimeInputs = [
      pkgs.jq
      pkgs.kitty
      pkgs.niri
      pkgs.tmux
      pkgs.util-linux
    ];
    text = ''
      exec 9>"$XDG_RUNTIME_DIR/nyxuri-scratchpad.lock"
      flock -n 9 || exit 0

      workspace="$(niri msg -j workspaces | jq -r '.[] | select(.is_focused) | .id')"
      window="$(niri msg -j windows | jq -r 'first(.[] | select(.app_id == "scratchpad") | "\(.id) \(.workspace_id)")')"
      if [[ -n $window ]]; then
        niri msg action close-window --id "''${window% *}"
        [[ ''${window#* } != "$workspace" ]] || exit 0
      fi
      niri msg action spawn -- kitty --app-id scratchpad --title Scratchpad \
        tmux new-session -A -D -s scratch \
        "fish -C 'function fish_greeting; end' -C 'set -g fish_history scratchpad'" \
        \; set-option status off \
        \; set-option mouse on \
        \; set-option history-limit 50000
    '';
  }
)
