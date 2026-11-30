{
  writeShellApplication,
  jq,
  systemd,
}:
writeShellApplication {
  name = "quit-app";
  runtimeInputs = [
    jq
    systemd
  ];
  text = ''
    quit() {
      case "$(cat "/proc/$1/comm" 2>/dev/null)" in
        steam | steamwebhelper) steam -shutdown ;;
        *) kill -TERM "$1" ;;
      esac
    }

    property() {
      busctl --user --json=short get-property "$1" "$2" "$3" "$4" | jq -r '.data'
    }

    case "''${1:-}" in
      window)
        pid=$(hyprctl activewindow -j | jq -r '.pid // 0')
        if [ "$pid" -gt 0 ]; then
          quit "$pid"
        fi
        ;;
      tray)
        for item in $(property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems | jq -r '.[]'); do
          service=''${item%%/*}
          path=/StatusNotifierItem
          if [ "$service" != "$item" ]; then
            path=/''${item#*/}
          fi
          if [ "$(property "$service" "$path" org.kde.StatusNotifierItem Id)" = "$2" ]; then
            quit "$(busctl --user --json=short call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus GetConnectionUnixProcessID s "$service" | jq -r '.data[0]')"
          fi
        done
        ;;
      *)
        echo "usage: quit-app window | quit-app tray <id>" >&2
        exit 2
        ;;
    esac
  '';
}
