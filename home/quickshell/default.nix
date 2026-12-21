{
  lib,
  config,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.modules.quickshell;
  palette = (import ../../common/theme.nix).colors;

  mkGrid =
    size:
    pkgs.runCommand "yorha-grid-${size}.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
      magick -size 12x12 xc:'${palette.surface}' -fill '${palette.bg}' \
        -draw 'rectangle 1,1 11,11' -write mpr:cell +delete \
        -size ${size} tile:mpr:cell $out
    '';

  wallpapers = {
    starfield-noise = "${../hyprland/wallpapers/starfield-noise.jpg}";
    candle-circle-bonfire = "${../hyprland/wallpapers/candle-circle-bonfire.png}";
    synthwave-city-sunset = "${../hyprland/wallpapers/synthwave-city-sunset.jpg}";
    cyberpunk-skyline = "${../hyprland/wallpapers/cyberpunk-skyline.jpg}";
    earthrise-duo = "${../hyprland/wallpapers/earthrise-duo.png}";
    overwatch-yorha = "${../hyprland/wallpapers/overwatch-yorha.png}";
    yorha-grid = toString (mkGrid "12x12");
  };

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
        readonly property string focusApp: "${getExe (pkgs.callPackage ../hyprland/focus-app.nix { })}"
        readonly property string wallpaper: "file://${wallpapers.${cfg.wallpaper}}"
        readonly property bool tileWallpaper: ${boolToString (cfg.wallpaper == "yorha-grid")}
        readonly property string launcherHistory: "${config.xdg.stateHome}/quickshell/launcher.json"
    }
  '';

  shell = pkgs.runCommand "quickshell-shell" { nativeBuildInputs = [ pkgs.qt6.qtshadertools ]; } ''
    cp -r ${./shell} $out
    chmod -R u+w $out
    qsb --qt6 -o $out/crop.frag.qsb $out/crop.frag
    cp ${pkgs.callPackage ../theme/qml.nix { }} $out/Theme.qml
    cp ${settings} $out/Config.qml
  '';

  startAfterNetworkManager = pkgs.writeShellScript "quickshell-after-networkmanager" ''
    for _ in {1..60}; do
      ${pkgs.systemd}/bin/busctl --system status org.freedesktop.NetworkManager &>/dev/null && break
      ${pkgs.coreutils}/bin/sleep 0.5
    done
    exec ${getExe config.programs.quickshell.package} --config shell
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

    wallpaper = mkOption {
      type = enum (attrNames wallpapers);
      default = "yorha-grid";
      description = "Which wallpaper to display.";
    };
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

    systemd.user.services.quickshell = {
      Unit = {
        PartOf = [ "hyprland-session.target" ];
        X-Restart-Triggers = [ "${shell}" ];
      };
      Service.ExecStart = mkForce "${startAfterNetworkManager}";
    };

    wayland.windowManager.hyprland.settings.bind = [
      (mkBind "ALT + SHIFT + 4" (ipc "screenshot region"))
      (mkBind "SUPER + TAB" (ipc "overview toggle"))
      (mkBind "ALT + SPACE" (ipc "launcher toggle"))
    ]
    ++ optionals cfg.brightness.enable [
      (mkLockedBind "XF86MonBrightnessUp" "${getExe pkgs.brightnessctl} set 5%+ && ${ipc "osd brightness"}")
      (mkLockedBind "XF86MonBrightnessDown" "${getExe pkgs.brightnessctl} set 5%- && ${ipc "osd brightness"}")
    ];
  };
}
