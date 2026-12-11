_final: prev: {
  eudic = prev.eudic.overrideAttrs (old: {
    # Upstream republishes eudic.deb under the same versioned URL.
    src = prev.fetchurl {
      inherit (old.src) url name;
      hash = "sha256-3R+qsBlAy/igGabYE+LvHwtQ32XrrNyWk5pNnwtNKJI=";
    };
    buildInputs = old.buildInputs ++ [ prev.libusb1 ];
  });
}
