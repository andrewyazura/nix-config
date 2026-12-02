{
  lib,
  config,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.modules.uxplay;
in
{
  options.modules.uxplay = {
    enable = mkEnableOption "Enable UxPlay, an AirPlay mirroring server";
  };

  config = mkIf cfg.enable {
    services.avahi = {
      enable = true;
      settings.publish = {
        disable-publishing = false;
        disable-user-service-publishing = false;
        publish-addresses = true;
      };
    };

    networking.firewall = {
      allowedTCPPorts = [
        7000
        7001
        7100
      ];
      allowedUDPPorts = [
        6000
        6001
        7011
      ];
    };

    systemd.user.services.uxplay = {
      description = "AirPlay Unix mirroring server";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = "${getExe pkgs.uxplay} -p";
        Restart = "on-failure";
      };
    };
  };
}
