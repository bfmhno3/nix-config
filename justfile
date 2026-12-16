# List recipes
default:
    @just --list

# Format Nix files; with no arguments the whole tree (the formatter skips hardware-configuration.nix)
fmt *files:
    nix fmt {{files}}

# Fail on unused Nix bindings
lint:
    git ls-files '*.nix' | grep -v 'hardware-configuration\.nix$' | xargs deadnix --fail

# Run every flake check
check:
    nix flake check --no-update-lock-file --no-write-lock-file --print-build-logs

# Evaluate all hosts and checks without building
eval:
    nix flake check --no-build --no-update-lock-file --no-write-lock-file

# Build and boot the headless test VM; exit with Ctrl-a x
vm:
    nix build .#nixosConfigurations.test-vm.config.system.build.vm
    ./result/bin/run-test-vm-vm

# Build a host configuration and show the package diff
build host=`hostname`:
    nh os build .#{{host}}

# Build and activate this machine's own configuration
switch:
    nh os switch .

# Run on the mainland build server: build racknerd there, then activate it over SSH
deploy-racknerd:
    nh os switch .#racknerd --target-host bfmhno3@198.44.31.116

# Update all flake inputs, or only the named ones
update *inputs:
    nix flake update {{inputs}}

# Update one release-based package and build it before reviewing the diff
update-pkg package:
    nix shell --inputs-from . nixpkgs#nix-update -c nix-update --flake --build {{quote(package)}}
