{
  lib,
  config,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.modules.quickshell;

  ipc = command: "${getExe' config.programs.quickshell.package "qs"} -c shell ipc call ${command}";

  mkBind = bind: command: {
    _args = [
      bind
      (generators.mkLuaInline "hl.dsp.exec_cmd('${command}')")
    ];
  };

  mkLockedBind = bind: command: {
    _args = [
      bind
      (generators.mkLuaInline "hl.dsp.exec_cmd('${command}')")
      { locked = true; }
    ];
  };

  settings = pkgs.writeText "Config.qml" ''
    pragma Singleton
    import Quickshell

    Singleton {
        readonly property string networkInterface: "${toString cfg.networkInterface}"
        readonly property bool battery: ${boolToString cfg.battery.enable}
        readonly property bool brightness: ${boolToString cfg.brightness.enable}
        readonly property string gh: "${getExe pkgs.gh}"
        readonly property string symbols: "${pkgs.material-symbols}/share/fonts/truetype/MaterialSymbolsRounded[FILL,GRAD,opsz,wght].ttf"
        readonly property string quitApp: "${getExe (pkgs.callPackage ../hyprland/quit-app.nix { })}"
    }
  '';

  shell = pkgs.runCommand "quickshell-shell" { nativeBuildInputs = [ pkgs.qt6.qtshadertools ]; } ''
    cp -r ${./shell} $out
    chmod -R u+w $out
    qsb --qt6 -o $out/crop.frag.qsb $out/crop.frag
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

    brightness.enable = mkEnableOption "backlight keys with a brightness popup";
  };

  config = mkIf cfg.enable {
    home.packages = [ pkgs.pwvucontrol ] ++ optional cfg.brightness.enable pkgs.brightnessctl;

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

    wayland.windowManager.hyprland.settings.bind = [
      (mkBind "ALT + SHIFT + 4" (ipc "screenshot region"))
      (mkBind "SUPER + TAB" (ipc "overview toggle"))
    ]
    ++ optionals cfg.brightness.enable [
      (mkLockedBind "XF86MonBrightnessUp" "${getExe pkgs.brightnessctl} set 5%+ && ${ipc "osd brightness"}")
      (mkLockedBind "XF86MonBrightnessDown" "${getExe pkgs.brightnessctl} set 5%- && ${ipc "osd brightness"}")
    ];
  };
}
