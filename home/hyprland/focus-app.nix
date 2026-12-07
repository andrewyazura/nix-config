{
  writeShellApplication,
  jq,
  procps,
  systemd,
}:
writeShellApplication {
  name = "focus-app";
  runtimeInputs = [
    jq
    procps
    systemd
  ];
  text = ''
    property() {
      busctl --user --json=short get-property "$1" "$2" "$3" "$4" | jq -r '.data'
    }

    for item in $(property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems | jq -r '.[]'); do
      service=''${item%%/*}
      path=/StatusNotifierItem
      if [ "$service" != "$item" ]; then
        path=/''${item#*/}
      fi
      if [ "$(property "$service" "$path" org.kde.StatusNotifierItem Id)" = "$1" ]; then
        pid=$(busctl --user --json=short call org.freedesktop.DBus /org/freedesktop/DBus org.freedesktop.DBus GetConnectionUnixProcessID s "$service" | jq -r '.data[0]')
        pids=$(echo "$pid"; pgrep -P "$pid" -x steamwebhelper || true)
        window=$(hyprctl clients -j | jq -r --arg pids "$pids" '($pids | split("\n") | map(tonumber)) as $pids | map(select(.mapped and (.pid | IN($pids[])))) | min_by(.focusHistoryID).address // empty')
        if [ -n "$window" ]; then
          hyprctl dispatch "hl.dsp.focus({ window = \"address:$window\" })"
        else
          busctl --user --timeout=2 call "$service" "$path" org.kde.StatusNotifierItem Activate ii 0 0
        fi
        exit
      fi
    done
    exit 1
  '';
}
