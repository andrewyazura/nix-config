{
  config,
  lib,
  pkgs,
  ...
}:
let
  javaPort = 25566;
  bedrockPort = 19132;

  mods = {
    "fabric-api" = pkgs.fetchurl {
      url = "https://cdn.modrinth.com/data/P7dR8mSH/versions/MkVuWdxf/fabric-api-0.168.0%2B26.3.jar";
      sha512 = "5637dc2caeb6b1c397340f8066b4ec3db442ba1b1a4801a10a8f76e9466b2fd7bae0da856fd7cc38d1f32d0b40d530e3e5b18395e4eb26f9f54c86089e771e21";
    };
    "lithium" = pkgs.fetchurl {
      url = "https://cdn.modrinth.com/data/gvQqBUqZ/versions/W9og9eYF/lithium-fabric-0.26.6%2Bmc26.3.jar";
      sha512 = "4c607a6088867b424d3b1ada329dc073090c617f85ca4eb8311bf415e57a499d4c0b02d6fbe3a54cadbe57b36cca6e16871371982dc4316bf37075fa95558403";
    };
    "geyser" = pkgs.fetchurl {
      url = "https://cdn.modrinth.com/data/wKkoqHrH/versions/7NHo77qz/Geyser-Fabric-2.12.2-b1326.jar";
      sha512 = "64f0295bc311b9793780bbd4f0892bed45547936a75e9a700184df98d8dadae69286c3ce7452b696ee577ba7f50171e9e234ea505edc59d7f7d0339170b47142";
    };
    "floodgate" = pkgs.fetchurl {
      url = "https://cdn.modrinth.com/data/bWrNNfkb/versions/m9eO07Zi/Floodgate-Fabric-2.2.7-b69.jar";
      sha512 = "9185fc96c0f301ee0867d83065c210277062ad3d1536e9d4231263fa32ed3223d008268c48de9e00f0e9a2240a2c45c438934d01efa40b1b523b0d072eb322d5";
    };
  };
in
{
  services.minecraft-servers.servers.sister = {
    enable = true;
    package = pkgs.fabricServers.fabric-26_3.override { jre_headless = pkgs.jdk25_headless; };
    jvmOpts = "-Xms1024M -Xmx2048M -XX:+ExitOnOutOfMemoryError";
    environment.LD_LIBRARY_PATH = lib.makeLibraryPath [ pkgs.openssl ];

    symlinks = lib.mapAttrs' (name: mod: lib.nameValuePair "mods/${name}.jar" mod) mods;

    files."config/Geyser-Fabric/config.yml".value = {
      bedrock = {
        port = bedrockPort;
        transport = "nethernet";
      };
      java.auth-type = "floodgate";
      config-version = 12;
    };

    whitelist = {
      andrewyazura = "2629aa63-faec-4548-bdc0-260850cf3cbf";
      ".andrewyazura" = "00000000-0000-0000-0009-01f8c29d7f79";
      ".sonichka7104" = "00000000-0000-0000-0009-01f68c664b09";
    };
    operators.andrewyazura = "2629aa63-faec-4548-bdc0-260850cf3cbf";

    serverProperties = {
      difficulty = "normal";
      enforce-secure-profile = false;
      gamemode = "survival";
      max-players = 5;
      motd = "sister";
      online-mode = true;
      server-port = javaPort;
      spawn-protection = 0;
      view-distance = 10;
      white-list = true;
    };
  };

  networking.firewall = {
    allowedTCPPorts = [ bedrockPort ];
    allowedUDPPorts = [ bedrockPort ];
    interfaces.tailscale0.allowedTCPPorts = [ javaPort ];
  };

  services.restic.backups.minecraft-sister = {
    user = "minecraft";
    repository = "rclone:gdrive-minecraft-backups:restic/minecraft-sister";
    passwordFile = config.sops.secrets.restic-password-minecraft.path;
    rcloneConfigFile = config.sops.secrets.rclone-config.path;
    initialize = true;
    paths = [ "/var/lib/restic-staging/sister" ];
    timerConfig = {
      OnCalendar = "*-*-* 04:30:00";
      Persistent = true;
    };
    pruneOpts = [
      "--keep-daily 14"
      "--keep-weekly 8"
      "--keep-monthly 12"
    ];
    backupPrepareCommand = lib.getExe (
      pkgs.writeShellApplication {
        name = "restic-prepare-minecraft-sister";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.rsync
          pkgs.systemd
          pkgs.tmux
        ];
        text = ''
          staging=/var/lib/restic-staging/sister
          log=/srv/minecraft/sister/logs/latest.log

          console() {
            tmux -S /run/minecraft/sister.sock send-keys C-u "$1" Enter
          }

          wait_for_save() {
            local inode=$1 size=$2 from
            for _ in $(seq 120); do
              from=$((size + 1))
              if [ "$(stat -c %i "$log")" != "$inode" ]; then
                from=1
              fi
              if tail -c +"$from" "$log" | grep -E '^\[[0-9:]+\] \[Server thread/INFO\]: (System chat: )?Saved the game$' > /dev/null; then
                return 0
              fi
              sleep 1
            done
            echo "no 'Saved the game' in $log after 120 s" >&2
            return 1
          }

          if systemctl is-active --quiet minecraft-server-sister.service; then
            trap 'console save-on' EXIT
            read -r inode size < <(stat -c '%i %s' "$log")
            console save-off
            console 'save-all flush'
            wait_for_save "$inode" "$size"
          fi

          rsync -a --delete /srv/minecraft/sister/world/ "$staging/world/"
        '';
      }
    );
  };

  systemd.services = {
    restic-backups-minecraft-sister.serviceConfig = {
      StateDirectory = "restic-staging/sister";
      StateDirectoryMode = "0700";
    };

    minecraft-server-sister.serviceConfig = {
      MemoryMax = "3G";
      RestrictAddressFamilies = [ "AF_NETLINK" ];
    };
  };
}
