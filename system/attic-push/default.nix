{
  lib,
  config,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.modules.attic-push;
in
{
  options.modules.attic-push = {
    enable = mkEnableOption "Push packages to the attic cache on every switch";

    packages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = "Packages whose outputs are pushed to the attic cache";
    };
  };

  config = mkIf cfg.enable {
    systemd.services.attic-push = {
      description = "Push packages to the bunker attic cache";
      wantedBy = [ "multi-user.target" ];
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      path = [
        pkgs.attic-client
        pkgs.gawk
      ];

      environment.XDG_CONFIG_HOME = "/run/attic-push";

      script = ''
        token=$(awk '{for (i = 1; i < NF; i++) if ($i == "password") print $(i + 1)}' ${config.sops.secrets.netrc.path})
        mkdir -p "$XDG_CONFIG_HOME/attic"
        cat > "$XDG_CONFIG_HOME/attic/config.toml" <<EOF
        [servers.bunker]
        endpoint = "https://cache.andrewyazura.com"
        token = "$token"
        EOF

        attic push bunker:main ${toString (concatMap (p: p.all or [ p ]) cfg.packages)}
      '';

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        RuntimeDirectory = "attic-push";
        RuntimeDirectoryMode = "0700";
        UMask = "0077";
      };
    };
  };
}
