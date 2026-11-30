{
  config,
  pkgs,
  ...
}:
let
  backupDir = "/disk_alpha/restic";
in
{
  users.users.restic = {
    isSystemUser = true;
    group = "restic";
  };
  users.groups.restic = { };

  sops.secrets = {
    restic-password = {
      sopsFile = ../../secrets/restic-password;
      format = "binary";
      owner = "restic";
      group = "restic";
      mode = "0400";
    };

    rclone-gdrive-minecraft-backups = {
      sopsFile = ../../secrets/rclone-gdrive-minecraft-backups-config;
      format = "binary";
      owner = "restic";
      group = "restic";
      mode = "0400";
    };
  };

  systemd.tmpfiles.settings.restic-copy-from-drive.${backupDir}.d = {
    user = "restic";
    group = "restic";
    mode = "0700";
  };

  systemd.services.restic-copy-from-drive = {
    description = "Copy the bunker restic repositories from Google Drive to disk_alpha";
    wants = [ "network-online.target" ];
    requires = [ "zfs-mount.service" ];
    after = [
      "network-online.target"
      "zfs-mount.service"
    ];
    path = [ pkgs.restic ];

    environment = {
      RCLONE_CONFIG = config.sops.secrets.rclone-gdrive-minecraft-backups.path;
      RESTIC_PASSWORD_FILE = config.sops.secrets.restic-password.path;
      RESTIC_FROM_PASSWORD_FILE = config.sops.secrets.restic-password.path;
      RESTIC_CACHE_DIR = "/var/cache/restic-copy-from-drive";
    };

    script = ''
      for repo in minecraft-bombas postgres; do
        export RESTIC_REPOSITORY=${backupDir}/$repo
        export RESTIC_FROM_REPOSITORY=rclone:gdrive-minecraft-backups:restic/$repo

        rc=0
        restic cat config --no-lock > /dev/null || rc=$?
        if [ "$rc" -eq 10 ]; then
          restic init --copy-chunker-params
        elif [ "$rc" -ne 0 ]; then
          exit "$rc"
        fi

        restic copy
        restic forget --prune --keep-daily 14 --keep-weekly 8 --keep-monthly 12 --keep-tag milestone
      done
    '';

    serviceConfig = {
      Type = "oneshot";
      User = "restic";
      Group = "restic";
      ExecStartPre = "${pkgs.util-linux}/bin/mountpoint -q /disk_alpha";
      CacheDirectory = "restic-copy-from-drive";
      CacheDirectoryMode = "0700";
      ReadWritePaths = [ backupDir ];
      Nice = 10;
      IOSchedulingClass = "idle";

      CapabilityBoundingSet = "";
      LockPersonality = true;
      MemoryDenyWriteExecute = true;
      NoNewPrivileges = true;
      PrivateDevices = true;
      PrivateTmp = true;
      ProtectClock = true;
      ProtectControlGroups = true;
      ProtectHome = true;
      ProtectHostname = true;
      ProtectKernelLogs = true;
      ProtectKernelModules = true;
      ProtectKernelTunables = true;
      ProtectProc = "invisible";
      ProtectSystem = "strict";
      RestrictAddressFamilies = [
        "AF_INET"
        "AF_INET6"
        "AF_UNIX"
      ];
      RestrictNamespaces = true;
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
      SystemCallArchitectures = "native";
      SystemCallFilter = [ "@system-service" ];
      UMask = "0077";
    };
  };

  systemd.timers.restic-copy-from-drive = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 07:00:00";
      Persistent = true;
    };
  };
}
