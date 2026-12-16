{
  config,
  lib,
  pkgs,
}:
{
  name,
  scope,
  component,
  enabled,
  source,
  seed ? null,
  identity,
}:
let
  desired =
    if enabled then
      pkgs.runCommandLocal "${name}-manifest" { } ''
        set -euo pipefail
        cd ${source}
        {
          printf '# %s\n' ${lib.escapeShellArg identity}
          find . \( -type f -o -type l \) -printf '%P\0' |
            while IFS= read -r -d "" path; do
              if [[ $path == *$'\n'* || $path == '#'* ]]; then
                echo 'reconcile: unrepresentable source path' >&2
                exit 1
              fi
              printf '%s\n' "$path"
            done | LC_ALL=C sort
        } > "$out"
      ''
    else
      pkgs.writeText "empty-manifest" "";
  activate = node: body: ''
    if [[ -v DRY_RUN ]]; then
      echo 'Would run ${node}'
    else
      (
        set -euo pipefail
        state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/nix-config/${scope}"
        manifest="$state_dir/${component}.manifest"
        ${body}
      )
    fi
  '';
  prune = ''
    if [[ -L $manifest || ( -e $manifest && ! -f $manifest ) ]]; then
      echo 'reconcile: invalid manifest' >&2
      exit 1
    fi
    if [[ -f $manifest ]]; then
      stale="$(${pkgs.gawk}/bin/gawk '
        /^#/ || !length { next }
        ARGIND == 1 { keep[$0] = 1; next }
        /\x00/ || /(^|\/)(\.|\.\.|)(\/|$)/ {
          print "reconcile: invalid manifest path" > "/dev/stderr"
          exit 1
        }
        !($0 in keep)
      ' ${desired} "$manifest")"

      # Validate every parent before removing even the first stale leaf.
      while IFS= read -r path; do
        parent="$HOME"
        while [[ $path == */* ]]; do
          parent+="/''${path%%/*}"
          if [[ -L $parent ]]; then
            echo 'reconcile: invalid manifest path' >&2
            exit 1
          fi
          path="''${path#*/}"
        done
      done <<< "$stale"
      while IFS= read -r path; do
        [[ -n $path ]] || continue
        ${pkgs.coreutils}/bin/rm -f -- "$HOME/$path"
      done <<< "$stale"
    fi
  '';
  install =
    if enabled then
      ''
        ${pkgs.rsync}/bin/rsync -a --chmod=Du+w,Fu+w ${source}/ "$HOME/"
      ''
      + lib.optionalString (seed != null) ''
        ${pkgs.rsync}/bin/rsync -a --ignore-existing --chmod=Du+w,Fu+w ${seed}/ "$HOME/"
      ''
      + ''
        ${pkgs.coreutils}/bin/mkdir -p "$state_dir"
        tmp="$(${pkgs.coreutils}/bin/mktemp "$manifest.XXXXXX")"
        trap '${pkgs.coreutils}/bin/rm -f -- "$tmp"' EXIT
        ${pkgs.coreutils}/bin/cat ${desired} > "$tmp"
        ${pkgs.coreutils}/bin/mv -fT "$tmp" "$manifest"
      ''
    else
      ''
        ${pkgs.coreutils}/bin/rm -f -- "$manifest"
      '';
in
{
  # All components must release old paths before any component takes ownership.
  "${name}Prune" = config.lib.dag.entryBetween [ "installPackages" ] [ "writeBoundary" ] (
    activate "${name}Prune" prune
  );
  ${name} = config.lib.dag.entryBetween [ "linkGeneration" ] [ "installPackages" ] (
    activate name install
  );
}
