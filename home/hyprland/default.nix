{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
with lib;
let
  cfg = config.modules.hyprland;
  theme = import ../../common/theme.nix;
  palette = theme.colors;

  argb = c: "0xFF${removePrefix "#" c}";
  unbrighten =
    coeff: c:
    let
      hex = removePrefix "#" c;
      channel =
        i:
        fixedWidthString 2 "0" (
          toHexString (builtins.floor (fromHexString (substring i 2 hex) / (1 + coeff) + 0.5))
        );
    in
    "0xFF${channel 0}${channel 2}${channel 4}";

  system = pkgs.stdenv.hostPlatform.system;
  hyprlandPkgs = inputs.hyprland.packages.${system};

  binds = import ./binds.nix {
    inherit lib lockCommand;
    quitApp = getExe (pkgs.callPackage ./quit-app.nix { });
  };

  gutter = theme.spacing.gutter;

  focusGradient = {
    colors = [
      palette.accent
      palette.accentAlt
    ];
    angle = 45;
  };

  lockShell = pkgs.runCommand "quickshell-lock" { nativeBuildInputs = [ pkgs.qt6.qtshadertools ]; } ''
    cp -r ${./lock} $out
    chmod -R u+w $out
    cp ${pkgs.callPackage ../theme/qml.nix { }} $out/Theme.qml
    substituteInPlace $out/LockSurface.qml \
      --replace-fail '@wallpaper@' 'file://${./wallpapers/starfield-noise.jpg}'
    qsb --qt6 -o $out/glitch.frag.qsb $out/glitch.frag
  '';

  lockCommand = "${getExe' pkgs.quickshell "qs"} -n -p ${lockShell}";
in
{
  options.modules.hyprland = with types; {
    enable = mkEnableOption "Enable hyprland configuration";

    output = mkOption {
      default = [ ];
      type = listOf (submodule {
        options = {
          output = mkOption { type = str; };
          mode = mkOption { type = str; };
          position = mkOption { type = str; };
          scale = mkOption {
            default = 1.0;
            type = float;
          };
          bitdepth = mkOption {
            default = null;
            type = nullOr int;
          };
          transform = mkOption {
            default = null;
            type = nullOr int;
          };
          cm = mkOption {
            default = null;
            type = nullOr str;
          };
          workspace = mkOption {
            default = null;
            type = nullOr str;
          };
          orientation = mkOption {
            default = null;
            type = nullOr str;
          };
        };
      });
    };
  };

  config = mkIf cfg.enable {
    home.packages = with pkgs; [
      grim
      playerctl
      wl-clipboard
    ];

    wayland.windowManager.hyprland = {
      enable = true;
      package = hyprlandPkgs.hyprland;
      portalPackage = hyprlandPkgs.xdg-desktop-portal-hyprland;

      configType = "lua";
      settings = {
        config = {
          general = {
            gaps_in = gutter / 2;
            gaps_out = gutter;
            border_size = theme.border.window;
            col = {
              active_border = focusGradient;
              inactive_border = palette.overlay;
              nogroup_border = palette.overlay;
              nogroup_border_active = focusGradient;
            };

            no_focus_fallback = true;
            resize_on_border = true;
            layout = "master";
            allow_tearing = true;
          };

          decoration = {
            rounding = theme.radius.window;
            blur.enabled = false;
            shadow.enabled = false;
            active_opacity = 1.0;
            inactive_opacity = 1.0;
          };

          master = {
            mfact = 0.6;
            new_status = "slave";
            new_on_top = true;
            orientation = "left";
          };

          binds = {
            movefocus_cycles_groupfirst = true;
          };

          group = {
            col = {
              border_active = focusGradient;
              border_inactive = palette.overlay;
            };
            groupbar = {
              gradients = true;
              gradient_rounding = theme.radius.groupbar;
              height = 20;
              indicator_height = 0;
              font_family = theme.fonts.sans;
              font_size = theme.fonts.size.groupbar;
              font_weight_active = "medium";
              font_weight_inactive = "medium";
              text_color = palette.bg;
              text_color_inactive = palette.text;
              col = {
                active = palette.accent;
                inactive = palette.overlay;
              };
            };
          };

          render = {
            direct_scanout = 1;
            cm_auto_hdr = 0;
          };

          misc = {
            background_color = palette.bg;
            disable_hyprland_logo = true;
            mouse_move_focuses_monitor = false;
          };

          xwayland = {
            use_nearest_neighbor = false;
            force_zero_scaling = true;
          };

          input = {
            kb_layout = "us,ua";
            kb_options = "grp:win_space_toggle,caps:swapescape";
            follow_mouse = 2;
            float_switch_override_focus = 0;
            force_no_accel = true;
            sensitivity = 0;
            touchpad.natural_scroll = true;
          };
        };

        window_rule = [
          {
            _args = [
              {
                match = {
                  class = ".*";
                };
                size = [
                  "min(window_w, monitor_w * 0.65)"
                  "min(window_h, monitor_h * 0.65)"
                ];
              }
            ];
          }
          {
            _args = [
              {
                match = {
                  class = "steam";
                  title = "notificationtoasts.*";
                };
                float = true;
              }
            ];
          }
          {
            _args = [
              {
                match = {
                  class = "cs2";
                };
                immediate = true;
                confine_pointer = true;
              }
            ];
          }
          {
            _args = [
              {
                match = {
                  class = "anki";
                };
                workspace = "special:scratch silent";
              }
            ];
          }
          {
            _args = [
              {
                match = {
                  class = "com.mitchellh.ghostty";
                };
                opacity = "1.0 override";
              }
            ];
          }
          {
            _args = [
              {
                match = {
                  pin = true;
                };
                opacity = "0.8 override";
              }
            ];
          }
        ];

        device = [
          {
            _args = [
              {
                name = "wooting-wooting-60he+";
                kb_options = "grp:win_space_toggle";
                kb_layout = "us,ua";
              }
            ];
          }
          {
            _args = [
              {
                name = "sonix-usb-device";
                kb_options = "grp:win_space_toggle";
                kb_layout = "us,ua";
              }
            ];
          }
        ];

        env = optional (config.home.sessionVariables ? QT_QPA_PLATFORMTHEME) {
          _args = [
            "QT_QPA_PLATFORMTHEME"
            config.home.sessionVariables.QT_QPA_PLATFORMTHEME
          ];
        };

        monitor = builtins.map (monitor: {
          _args = [ (filterAttrs (n: v: n != "workspace" && n != "orientation" && v != null) monitor) ];
        }) cfg.output;

        workspace_rule =
          builtins.map (monitor: {
            _args = [
              {
                inherit (monitor) workspace;
                monitor = monitor.output;
                default = true;
              }
            ];
          }) (filter (monitor: monitor.workspace != null) cfg.output)
          ++ builtins.map (monitor: {
            _args = [
              {
                workspace = "m[${monitor.output}]";
                layout_opts = {
                  inherit (monitor) orientation;
                };
              }
            ];
          }) (filter (monitor: monitor.orientation != null) cfg.output);
      }
      // binds;
    };

    xdg.configFile."hypr/hyprtoolkit.conf".text = ''
      background = ${argb palette.bg}
      base = ${argb palette.bg}
      alternate_base = ${unbrighten 0.5 palette.bg}
      text = ${argb palette.text}
      bright_text = ${argb palette.bright}
      link_text = ${argb palette.blue}
      accent = ${argb palette.accent}
      accent_secondary = ${argb palette.accentAlt}
      rounding_large = ${toString theme.radius.launcherLarge}
      rounding_small = ${toString theme.radius.launcherSmall}
      font_size = ${toString theme.fonts.size.launcher}
      font_family = ${theme.fonts.sans}
      font_family_monospace = ${theme.fonts.mono}
    '';

    services = {
      hypridle = {
        enable = true;
        settings = {
          general = {
            lock_cmd = lockCommand;
            before_sleep_cmd = "loginctl lock-session";
            after_sleep_cmd = ''hyprctl dispatch "hl.dsp.dpms('on')"'';
          };
        };
      };

    };

    home.pointerCursor = {
      enable = true;
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
      size = 32;
      gtk.enable = true;
      hyprcursor.enable = true;
    };

    systemd.user.sessionVariables = {
      XCURSOR_THEME = config.home.pointerCursor.name;
      XCURSOR_SIZE = config.home.pointerCursor.size;
    };
  };
}
