{
  lib,
  config,
  ...
}:
with lib;
let
  cfg = config.modules.mako;
  theme = import ../../common/theme.nix;
  colors = theme.colors;
  edge = toString theme.spacing.edge;
in
{
  options.modules.mako = {
    enable = mkEnableOption "Enable mako notification daemon";
  };

  config = mkIf cfg.enable {
    services.mako = {
      enable = true;
      settings = {
        anchor = "top-right";
        layer = "overlay";
        margin = "0,${edge},${edge}";
        padding = theme.spacing.padding;
        width = 380;
        height = 160;
        default-timeout = 5000;

        font = "${theme.fonts.sans} ${toString theme.fonts.size.notification}";
        background-color = colors.bg;
        text-color = colors.text;
        border-color = colors.overlay;
        border-size = theme.border.panel;
        border-radius = theme.radius.notification;
        progress-color = "over ${colors.raised}";

        icons = true;
        max-icon-size = 48;
        format = "<span color='${colors.subtle}'>%a</span>\\n<b>%s</b>\\n%b";

        "urgency=low".text-color = colors.subtle;

        "mode=do-not-disturb".invisible = 1;

        "urgency=critical" = {
          border-color = colors.red;
          default-timeout = 0;
        };
      };
    };
  };
}
