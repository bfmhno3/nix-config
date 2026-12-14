{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mySystem.dev.claudeDesktop;
  agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  # Cowork probes absolute paths inside the app's private /usr.
  claudeDesktop = agents.claude-desktop.override (old: {
    buildFHSEnv =
      args:
      old.buildFHSEnv (
        args
        // {
          profile = (args.profile or "") + "\nexport PATH=${lib.makeBinPath [ pkgs.qemu_kvm ]}:$PATH\n";
          extraBuildCommands = (args.extraBuildCommands or "") + ''

            (
              set -e
              cd "$out/usr"
              mkdir -p libexec
              for kind in CODE VARS; do
                firmware="share/OVMF/OVMF_''${kind}_4M.fd"
                if ! test -e "$firmware"; then
                  ln -sT "OVMF_$kind.fd" "$firmware"
                fi
                test -f "$firmware"
                test -s "$firmware"
              done
              if ! test -e libexec/virtiofsd; then
                ln -sT ../bin/virtiofsd libexec/virtiofsd
              fi
              for executable in libexec/virtiofsd ${pkgs.qemu_kvm}/bin/qemu-system-x86_64; do
                test -f "$executable"
                test -x "$executable"
              done
            )
          '';
        }
      );
  });
in
{
  options.mySystem.dev.claudeDesktop.enable = lib.mkEnableOption "the official Claude desktop app";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ claudeDesktop ];

    boot.kernelModules = [ "vhost_vsock" ];

    # The micro-VM opens /dev/kvm.
    users.users.${config.mySystem.core.base.username}.extraGroups = [ "kvm" ];
  };
}
