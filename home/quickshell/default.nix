{
  lib,
  config,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.modules.quickshell;

  settings = pkgs.writeText "Config.qml" ''
    pragma Singleton
    import Quickshell

    Singleton {
        readonly property string networkInterface: "${toString cfg.networkInterface}"
        readonly property bool battery: ${boolToString cfg.battery.enable}
    }
  '';

  shell = pkgs.runCommand "quickshell-shell" { } ''
    cp -r ${./shell} $out
    chmod -R u+w $out
    cp ${pkgs.callPackage ../theme/qml.nix { }} $out/Theme.qml
    cp ${settings} $out/Config.qml
  '';
in
{
  options.modules.quickshell = with types; {
    enable = mkEnableOption "Quickshell desktop shell";

    networkInterface = mkOption {
      type = nullOr str;
      default = null;
      description = "Interface shown by the network module. Null follows the default route.";
    };

    battery.enable = mkEnableOption "battery module";
  };

  config = mkIf cfg.enable {
    home.packages = [ pkgs.pwvucontrol ];

    programs.quickshell = {
      enable = true;
      configs.shell = shell;
      activeConfig = "shell";
      systemd = {
        enable = true;
        target = "hyprland-session.target";
      };
    };

    systemd.user.services.quickshell.Unit = {
      PartOf = [ "hyprland-session.target" ];
      X-Restart-Triggers = [ "${shell}" ];
    };
  };
}
