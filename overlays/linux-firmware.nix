_final: prev: {
  # linux-firmware 20261224 ships WCN6855 amss.bin 3.6510.45, which times out
  # MHI initialization on hw2.1 (QCNFA765) with -110. Keep 20261124 until fixed.
  linux-firmware = prev.linux-firmware.overrideAttrs (_: {
    version = "20261124";
    src = prev.fetchFromGitLab {
      owner = "kernel-firmware";
      repo = "linux-firmware";
      tag = "20261124";
      hash = "sha256-7iWet8RejUgm9L2oiZkUiWoW7NvtKZ+fBaVDFgGLcnM=";
    };
  });
}
