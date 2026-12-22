{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.modules.tailscale;
  desktop = config.modules.profiles.desktop.enable;
in
{
  options.modules.tailscale = {
    enable = lib.mkEnableOption "tailscale";
  };

  config = lib.mkIf cfg.enable {
    services = {
      tailscale = {
        enable = true;
        openFirewall = true;
        extraSetFlags = [ "--netfilter-mode=off" ] ++ lib.optional desktop "--operator=andrew";
      };
      openssh.enable = true;
    };

    systemd.user.services.tailscale-systray = lib.mkIf desktop {
      description = "Tailscale system tray";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      path = [
        pkgs.wl-clipboard
        pkgs.xdg-utils
      ];
      serviceConfig = {
        ExecStart = "${lib.getExe config.services.tailscale.package} systray --theme dark:nobg";
        Restart = "on-failure";
        RestartSec = 2;
      };
    };
  };
}
