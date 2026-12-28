# Third-party content

## Illogical Impulse

The Illogical Impulse desktop comes from <https://github.com/end-4/dots-hyprland> at upstream revision `cbd6bd02f80547431d0e68b095f1d3ae4aeab201`. `pkgs/illogical-impulse.nix` fetches the Quickshell shell, scripts, and color templates and applies `patches/illogical-impulse-nix-store.patch`. The rest is a Nix translation: `home/desktop/hyprland/themes/end-4/dots-hyprland`, `home/core/themes/end-4/dots-hyprland`, and the components under `home/desktop/hyprland/components`.

To update, review `https://github.com/end-4/dots-hyprland/compare/cbd6bd02f80547431d0e68b095f1d3ae4aeab201...main`, port the relevant changes under `dots` outside `dots/.config/quickshell/ii`, and replace the revision here and the revision, hash, and version in `pkgs/illogical-impulse.nix`.

Illogical Impulse is licensed under GPL-3.0; `home/desktop/hyprland/themes/end-4/dots-hyprland/LICENSE` applies to these files. The root `LICENSE` MIT declaration does not cover them.

## Nyxuri

The Nyxuri desktop is a Nix translation of <https://github.com/ech678/Nyxuri> at upstream revision `0c95db1e773a85eeea9deec16dbafdf981e4c421`. It covers `plugins/{fastfetch,fcitx5-rime,fish,kitty,niri,noctalia,starship,theme,wallpapers,xdg-desktop-portal,zed}`. The translated files are `home/desktop/niri/themes/ech678/nyxuri`, `home/core/themes/ech678/nyxuri`, and the Nyxuri parts of the components under `home/desktop/niri/components`. The files under `templates` are unmodified copies.

To update, review `https://github.com/ech678/Nyxuri/compare/0c95db1e773a85eeea9deec16dbafdf981e4c421...main`, port the relevant changes, and replace the revision here and in `home/desktop/niri/components/wallpapers.nix`.

Nyxuri is licensed under GPL-3.0; `home/desktop/niri/themes/ech678/nyxuri/LICENSE` applies to these files. The root `LICENSE` MIT declaration does not cover them.

## Noctara-Dots

The Noctara desktop is a Nix translation of <https://github.com/deadduck-09/Noctara-Dots> at upstream revision `6d8ca934b7588530ae52d9ba1c26134159b091ab`, Copyright (C) 2026 Gigi. The translated files are `home/desktop/niri/themes/deadduck-09/noctara-dots` and the Noctara parts of `home/core/starship.nix` and the components under `home/desktop/niri/components`. The pixel font and the wallpaper are not stored here; the build downloads them from that revision.

Noctara-Dots is licensed under GPL-3.0-or-later; `home/desktop/niri/themes/deadduck-09/noctara-dots/LICENSE` applies to these files. The root `LICENSE` MIT declaration does not cover them.

## lukasz-sz96/nixos-config

The amber glass desktop follows the look of <https://github.com/lukasz-sz96/nixos-config> at upstream revision `f6093b400f3def8f0b7c453f1d494df7ac4eeba2`. That repository has no license, so `home/desktop/niri/themes/lukasz-sz96/nixos-config` is an independently written configuration and no upstream file is copied.

Its wallpaper is [Arashiyama, Part II](https://commons.wikimedia.org/wiki/File:Arashiyama,_Part_II_-_Arashiyama7534.jpg) by lumoplank, released under CC0; the build downloads it from Wikimedia Commons.
