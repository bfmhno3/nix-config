{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.core.packages;
in
{
  imports = [ inputs.nix-index-database.homeModules.nix-index ];

  options.myHome.core.packages.enable = lib.mkEnableOption "core user packages";
  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      fastfetch
      nnn
      zip
      xz
      unzip
      p7zip
      ripgrep
      dust
      nvd
      fd
      jq
      yq-go
      delta
      yazi
      xh
      trippy
      fzf
      dnsutils
      ldns
      aria2
      socat
      ipcalc
      cowsay
      file
      which
      tree
      gnused
      gnutar
      gawk
      zstd
      gnupg
      nix-output-monitor
      glow
      btop
      iotop
      iftop
      strace
      ltrace
      lsof
      sysstat
      lm_sensors
      pciutils
      usbutils
      wget
      curl
    ];

    programs.direnv = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };

    programs.zoxide = {
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
      options = [
        "--cmd"
        "z"
      ];
    };

    programs.nix-index.enable = true;
    programs.nix-index-database.comma.enable = true;
  };
}
