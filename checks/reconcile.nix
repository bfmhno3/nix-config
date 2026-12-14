{
  self,
  inputs,
  pkgs,
}:
let
  inherit (pkgs) lib;
  hm = self.nixosConfigurations.test-vm.config.home-manager.users.bfmhno3;
  dag = inputs.home-manager.lib.hm.dag;
  reconcile = import ../home/desktop/common/reconcile.nix {
    config = hm;
    inherit pkgs lib;
  };
  source = pkgs.runCommand "fixture-source" { } ''
    mkdir "$out"
    echo new > "$out/shared"
    ln -s shared "$out/link"
  '';
  seed = pkgs.runCommand "fixture-seed" { } ''
    mkdir "$out"
    echo default > "$out/custom"
    echo initial > "$out/first"
  '';
  fixture =
    component: enabled: initial:
    reconcile {
      name = "fixture${lib.toUpper component}";
      scope = "fixture";
      inherit component enabled;
      identity = "test:${component}";
      source = if enabled then source else throw "disabled source forced";
      seed = initial;
    };
  mkActivation =
    entries:
    let
      invalid = "Invalid reconciliation order";
      sorted = (dag.topoSort (hm.home.activation // entries)).result or (throw invalid);
      index = name: lib.lists.findFirstIndex (node: node.name == name) (throw invalid) sorted;
      ordered =
        name:
        index "writeBoundary" < index "${name}Prune"
        && index "${name}Prune" < index "installPackages"
        && index "installPackages" < index name
        && index name < index "linkGeneration";
      nodes = builtins.filter (node: builtins.hasAttr node.name entries) sorted;
    in
    assert lib.assertMsg (lib.all ordered [
      "fixtureA"
      "fixtureZ"
    ]) invalid;
    pkgs.writeShellScript "fixture-activation" ''
      set -euo pipefail
      ${lib.concatMapStringsSep "\n" (node: node.data) nodes}
    '';
  activation = enabled: initial: mkActivation (fixture "a" enabled initial // fixture "z" false null);
  install = activation true seed;
  disable = activation false null;
in
pkgs.runCommand "desktop-reconcile" { } ''
  set -euo pipefail
  export HOME="$TMPDIR/home" XDG_STATE_HOME="$TMPDIR/state"
  state="$XDG_STATE_HOME/nix-config/fixture"
  mkdir -p "$HOME" "$state"
  cd "$HOME"
  a="$state/a.manifest"
  z="$state/z.manifest"
  printf '# old\n\nold file\nshared\n' > "$z"
  touch 'old file'
  echo former > shared
  echo mine > mine
  echo edited > custom
  cp -a "$HOME" "$TMPDIR/before"
  cp -a "$XDG_STATE_HOME" "$TMPDIR/previous"
  DRY_RUN=1 ${install}
  diff -r "$TMPDIR/before" "$HOME"
  diff -r "$TMPDIR/previous" "$XDG_STATE_HOME"
  for pass in 1 2; do
    ${install}
    test ! -e 'old file'
    test ! -e "$z"
    test "$(cat shared)" = new
    test "$(readlink link)" = shared
    test "$(cat mine)" = mine
    test "$(cat custom)" = edited
    test "$(cat first)" = initial
    printf '# test:a\nlink\nshared\n' | cmp - "$a"
  done
  ${disable}
  test ! -e shared
  test ! -L link
  test ! -e "$a"
  test "$(cat custom)" = edited
  test "$(cat first)" = initial

  echo outside > "$TMPDIR/outside"
  ln -s .. escape
  for path in ../outside escape/outside /outside dir//leaf ./leaf; do
    printf 'mine\n%s\n' "$path" > "$a"
    if ${disable} 2>error; then exit 1; fi
    grep -F 'reconcile: invalid manifest path' error
    test "$(cat mine)" = mine
    test "$(cat "$TMPDIR/outside")" = outside
  done
  printf '# original\nshared\n' > "$a"
  if ${activation true "${seed}/missing"}; then exit 1; fi
  test "$(cat shared)" = new
  printf '# original\nshared\n' | cmp - "$a"
  touch "$out"
''
