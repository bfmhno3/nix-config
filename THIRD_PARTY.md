# Third-party content

## Illogical Impulse

The vendored Illogical Impulse content under `home/desktop/hyprland/themes/end-4/dots-hyprland` originates from <https://github.com/end-4/dots-hyprland> at upstream revision `42d0aae17b744a38cd05c9044c189bfc9b13869a`.

The content has been trimmed and reorganized for this repository. `home/desktop/hyprland/themes/end-4/dots-hyprland/LICENSE` and licenses nested below that directory continue to apply to their corresponding third-party content. The root `LICENSE` MIT declaration does not cover this vendored subtree.

## Nyxuri

The Nyxuri desktop is a Nix translation of <https://github.com/ech678/Nyxuri> at upstream revision `0c95db1e773a85eeea9deec16dbafdf981e4c421`. It covers `plugins/{fastfetch,fcitx5-rime,fish,kitty,niri,noctalia,starship,theme,wallpapers,xdg-desktop-portal,zed}`. The translated files are `home/desktop/niri/themes/ech678/nyxuri`, `home/core/themes/ech678/nyxuri`, and the components under `home/desktop/niri/components`. The files under `templates` are unmodified copies.

To update, review `https://github.com/ech678/Nyxuri/compare/0c95db1e773a85eeea9deec16dbafdf981e4c421...main`, port the relevant changes, and replace the revision here and in `home/desktop/niri/components/wallpapers.nix`.

Nyxuri is licensed under GPL-3.0; `home/desktop/niri/themes/ech678/nyxuri/LICENSE` applies to these files. The root `LICENSE` MIT declaration does not cover them.
