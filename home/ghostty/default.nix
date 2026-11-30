{
  lib,
  config,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.modules.ghostty;
  colors = (import ../../common/theme.nix).colors;
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  mock = pkgs.emptyDirectory // {
    meta = {
      mainProgram = "ghostty";
    };
  };
in
{
  options.modules.ghostty = {
    enable = mkEnableOption "Enable ghostty configuration";

    fontFamily = mkOption {
      type = types.str;
      default = "JetBrainsMono Nerd Font";
      description = "Ghostty font family";
    };

    fontSize = mkOption {
      type = types.int;
      default = 9;
      description = "Ghostty font size";
    };

    fontStyle = mkOption {
      type = types.str;
      default = "Regular";
      description = "Ghostty font style";
    };

    freetypeLoadFlags = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Ghostty FreeType load flags (Linux only)";
    };

    backgroundOpacity = mkOption {
      type = types.float;
      default = 1.0;
      description = "Ghostty background opacity";
    };
  };

  config = mkIf cfg.enable {
    programs.ghostty = {
      enable = true;
      enableZshIntegration = true;
      package = if isDarwin then mock else pkgs.ghostty;

      settings = {
        background = colors.bg;
        foreground = colors.text;
        cursor-color = colors.accent;
        cursor-text = colors.bg;
        selection-background = colors.overlay;
        selection-foreground = colors.bright;

        palette = imap0 (i: c: "${toString i}=${c}") (import ../../common/ansi.nix);

        alpha-blending = "linear-corrected";
        background-opacity = cfg.backgroundOpacity;
        background-opacity-cells = true;
        font-family = cfg.fontFamily;
        font-size = cfg.fontSize;
        font-style = cfg.fontStyle;
        keybind = [
          "ctrl+enter=unbind"
        ];
        shell-integration-features = [
          "ssh-terminfo"
          "ssh-env"
        ];
        window-decoration = "server";
        window-inherit-working-directory = false;
        working-directory = "home";
      }
      // optionalAttrs isDarwin {
        font-thicken = true;
      }
      // optionalAttrs (!isDarwin && cfg.freetypeLoadFlags != null) {
        freetype-load-flags = cfg.freetypeLoadFlags;
      };
    };
  };
}
