{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.mySystem.desktop.greetd;
  defaultSession = config.services.displayManager.defaultSession;
  greeterUser = config.services.greetd.settings.default_session.user;
  greeterGroup =
    if config.users.users.${greeterUser}.group != "" then
      config.users.users.${greeterUser}.group
    else
      "greeter";
  greeterConfig = pkgs.writeText "greeter.toml" ''
    [auth]
    allow_empty_password = true

    # Without a theme wlroots falls back to a built-in cursor that ignores the output scale.
    [cursor]
    theme = "Adwaita"
    size = 24
    path = "${pkgs.adwaita-icon-theme}/share/icons"
  '';
in
{
  options.mySystem.desktop.greetd.enable =
    lib.mkEnableOption "greetd display manager with Noctalia greeter";

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = !config.mySystem.desktop.sddm.enable;
        message = "mySystem.desktop.greetd and mySystem.desktop.sddm cannot both be enabled";
      }
    ];

    services.greetd = {
      enable = true;
      # NixOS session files exist only under sessionData, and the greeter scans XDG_DATA_DIRS/wayland-sessions.
      settings.default_session.command = lib.concatStringsSep " " (
        [
          "${pkgs.coreutils}/bin/env"
          "XDG_DATA_DIRS=${config.services.displayManager.sessionData.desktops}/share:/run/current-system/sw/share"
          "${pkgs.noctalia-greeter}/bin/noctalia-greeter-session"
        ]
        ++ lib.optionals (defaultSession != null) [
          "--"
          "--session"
          defaultSession
        ]
      );
    };
    systemd.services.greetd.path = [ pkgs.dbus ];
    environment.systemPackages = [ pkgs.noctalia-greeter ];
    systemd.tmpfiles.packages = [ pkgs.noctalia-greeter ];
    # Empty submit starts PAM without a password, which is how the greeter
    # exposes fingerprint and face authentication.
    systemd.tmpfiles.settings."10-noctalia-greeter" = {
      "/var/lib/noctalia-greeter".d = {
        user = greeterUser;
        group = greeterGroup;
        mode = "0750";
      };
      "/var/lib/noctalia-greeter/greeter.toml"."L+" = {
        argument = "${greeterConfig}";
        user = greeterUser;
        group = greeterGroup;
      };
    };

    security.polkit = {
      enable = true;
      extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (action.id == "org.noctalia.greeter.apply-appearance" && subject.isInGroup("wheel")) {
            return polkit.Result.YES;
          }
        });
      '';
    };
  };
}
