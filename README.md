# nix-config

Personal NixOS and Home Manager configuration with six exported hosts:

- `thinkpad-t14s`: physical AMD laptop running niri with the `lukasz-sz96/nixos-config` theme. Source: `hosts/thinkpad-t14s`.
- `test-vm`: headless disposable VM for validating the shared system and Home Manager cores. Source: `hosts/examples/test-vm`.
- `wsl2`: personal WSL configuration for the `joe` user. Source: `hosts/wsl2`.
- `racknerd`: relay VPS. Source: `hosts/racknerd`.
- `azure`: Azure VM in Japan East, user `joe`. Source: `hosts/azure`; see [docs/azure.md](docs/azure.md).
- `rpi5`: Raspberry Pi 5 robot computer (`aarch64-linux`, microSD). Source: `hosts/rpi5`; see [docs/rpi5.md](docs/rpi5.md).

The physical host output is tied to its generated hardware configuration and must not be activated on other hardware. The WSL output is also personal configuration, not a generic anonymous example.

The hosts and other devices share an EasyTier virtual LAN; see [docs/easytier.md](docs/easytier.md).

## Architecture

`lib/mk-host.nix` provides one `mkHost` factory (instantiated in `flake.nix`). Its required parameters are `system`, `hostName`, `hostPath`, `username`, `stateVersion`, `gitName`, and `gitEmail`; `extraModules` defaults to an empty list. `mkHost` assigns the identity values to `mySystem.core.base` and `myHome.core.user`/`myHome.core.git` and passes `myLib` to system and Home Manager modules, so host files never receive them as arguments. Explicit `hostPath` values decouple source layout from runtime hostnames and flake output names.

`modules/default.nix` centrally registers every reusable NixOS module, and `home/default.nix` centrally registers every reusable Home Manager module. Host files contain machine-local configuration and select behavior through `mySystem.*` and `myHome.*` options instead of importing reusable features. `myHome.core.enable` turns on the whole headless user core; hosts only state exceptions.

Desktops are kept as a library even when no host selects them. `myHome.desktop.theme` (`"ech678/Nyxuri"`, `"lukasz-sz96/nixos-config"`, `"deadduck-09/Noctara-Dots"`, or `"end-4/dots-hyprland"`) selects a compositor, a shell, and themed programs. `myHome.desktop.compositors.*`, `shells.*`, and `programs.*` override single parts, for example a `shells.noctalia.theme` that differs from the niri theme. The supported pairs are niri with Noctalia and Hyprland with Illogical Impulse.

The root flake builds on `x86_64-linux` and exposes:

- NixOS configurations: `thinkpad-t14s`, `test-vm`, `wsl2`, `racknerd`, `azure`, `rpi5`
- Packages: every recipe registered in `pkgs/default.nix`
- A maintenance development shell with `treefmt`, `deadnix`, `nh`, and `statix`
- The nixpkgs integration overlay as `overlays.default`

Packages that the stable nixpkgs branch has not caught up with come from the `nixpkgs-unstable` input and are selectable in any system or Home Manager module as `pkgs.unstable.<attribute>`, for example `pkgs.unstable.vscode` in `home/dev/`. Packages from `numtide/llm-agents.nix` are exposed as `pkgs.llm-agents.<attribute>` via `overlays/llm-agents.nix`. `overlays.default` keeps exposing repository packages only; `overlays/unstable.nix` and `overlays/llm-agents.nix` provide those attributes.

```text
lib/                      lightweight shared helpers (mkHost)
modules/default.nix       explicit NixOS option registry
modules/core/             selectable shared system core
modules/desktop/          reusable desktop services
modules/hardware/         reusable hardware features
modules/network/          network tooling and access
modules/dev/              host-level development integrations
hosts/<hostname>/         physical machine configuration and assets
hosts/lowmem-installer/   kexec installer for 1 GiB VMs (not a host)
hosts/examples/           exported nonphysical reference configurations
home/default.nix          explicit Home Manager option registry
home/core/                selectable headless user environment
home/desktop/             desktop environment and display integration
home/apps/                desktop applications
home/dev/                 user development tools
pkgs/                     repository-owned package recipes
patches/                  patch files applied by packages or prepared upstream
overlays/                 nixpkgs package integration and modifications
checks/                   flake checks beyond package builds
```

Generated physical-host `hardware-configuration.nix` files are immutable repository inputs. Never edit, format, regenerate, or normalize them.

## First use

Clone the repository into the path used by `NH_FLAKE`:

```sh
mkdir -p "$HOME/.config"
git clone https://github.com/bfmhno3/nix-config.git "$HOME/.config/nix-config"
```

## Build and test

```sh
nix fmt <changed-hand-written-nix-files>
nix flake check
nix build .#nixosConfigurations.test-vm.config.system.build.vm
./result/bin/run-test-vm-vm
nh os build .#thinkpad-t14s
```

Activate the physical host only from that machine:

```sh
nh os switch .#thinkpad-t14s
```

## Releases and support

Git tags and `CHANGELOG.md` define project versions. `system.stateVersion` and `home.stateVersion` remain `"26.05"` compatibility state values; they do not change automatically with the `v1.0.0` project release.

Renovate maintains the root lock file on `dev` without automerge. If the Renovate GitHub App is unavailable, update and verify each flake explicitly:

```sh
nix flake update
nix flake check --no-write-lock-file --print-build-logs
```

`just update meta-rules-dat` refreshes only the MetaCubeX release snapshot. Build it with `nix build .#meta-rules-dat`. dae reads its GeoSite and GeoIP databases from this snapshot. Hosts that enable Sparkle also manage its GeoSite, GeoIP, country and ASN databases in both `work` and `test`: keep in-app geodata updates off, quit Sparkle before `just switch` and reopen it to load the new snapshot.

For release-based and vendor-download recipes in `pkgs/` (`bbdown`, `cc-switch`, `cnki-cli`, `lceda-pro`, `misterdownloadmanager`, `mq`), `.github/workflows/nix-update.yml` runs daily on `dev`, opens one PR per package against `dev`, and enables auto-merge. Locally, run `just update-pkg mq` (replace `mq` with the package name). This runs `nix-update --flake --build --use-update-script`. Review the version, source and dependency hashes before committing. `lceda-pro` has its own `passthru.updateScript` that reads the latest version from the vendor download page. Packages pinned to specific commits may need a custom updater.

See `THIRD_PARTY.md` for vendored source and license boundaries.