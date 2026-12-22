#!/bin/sh

# Prints the widget's JSON. The bar shows only whether Tailscale is connected, so the timer asks
# Tailscale for its state alone, which takes one command. While the popup is open, status.js also
# reads the exit nodes, devices, settings and accounts; the popup opens with the last of those it
# read, until it reads them again.
#
# The popup runs "status.sh open" as it opens and "status.sh close" as it closes.

# The user's own temporary folder, which no one else can write to, unlike /tmp.
dir=${TMPDIR:-$(getconf DARWIN_USER_TEMP_DIR)}
# Named after the bar's configuration too, so another bar with this widget can't close its popup.
# STABLEBAR_CONFIG arrived in StableBar 0.18.0.
bar=$(printf '%s' "${STABLEBAR_CONFIG:-${CONFIG_DIR:-}}" | cksum)
bar=${bar%% *}
open="$dir/stablebar-tailscale-$bar-$NAME.open"
# The details status.js read last, after a line with the status and IP they were read with.
cache="$dir/stablebar-tailscale-$bar-$NAME.json"
# The details name the devices and their IPs.
umask 077

case ${1:-} in
  open)
    : > "$open"
    exit 0
    ;;
  close)
    rm -f "$open"
    exit 0
    ;;
esac

# A bar that starts has no popup open, even if it quit with one open.
[ "${SENDER:-}" != startup ] || rm -f "$open"

nl='
'
if [ -f "$open" ]; then
  details=$(osascript -l JavaScript "$PACKAGE_DIR/scripts/status.js" 2> /dev/null || true)
  case $details in
    *"$nl{"*"}")
      # Replaced whole, so a run reading it never sees half of it.
      printf '%s\n' "$details" > "$cache.$$"
      mv -f "$cache.$$" "$cache"
      json=${details#*"$nl"}
      # Every 5 seconds while the popup shows them.
      printf '%s,"interval":5}\n' "${json%\}}"
      exit 0
      ;;
  esac
fi

status=$("$PACKAGE_DIR/scripts/tailscale.sh" status --json --peers=false 2> /dev/null || true)
# BackendState is Running, Starting, Stopped, NeedsLogin or NeedsMachineAuth; missing when
# Tailscale isn't running. plutil before macOS 26 prints its errors to stdout, so its exit status
# decides.
state=$(printf '%s' "$status" | plutil -extract BackendState raw -o - - 2> /dev/null) || state=""

# The IPv4 address among TailscaleIPs, such as ["100.101.102.103","fd7a:115c:a1e0::1"].
ip=""
if [ "$state" = Running ]; then
  ips=$(printf '%s' "$status" | plutil -extract TailscaleIPs json -o - - 2> /dev/null) || ips=""
  rest=${ips#\[}
  rest=${rest%]}
  while [ -n "$rest" ]; do
    item=${rest%%,*}
    if [ "$item" = "$rest" ]; then rest=""; else rest=${rest#*,}; fi
    item=${item#\"}
    item=${item%\"}
    case $item in
      *[!0-9.]* | "") ;;
      *.*)
        ip=$item
        break
        ;;
    esac
  done
fi

# The shell running a click expands $PACKAGE_DIR.
# shellcheck disable=SC2016
ts='\"$PACKAGE_DIR/scripts/tailscale.sh\"'
interval=""
case $state in
  Running) icon=circle.grid.3x3.fill look=active label=Connected action=Disconnect toggle="$ts down" ;;
  Starting)
    icon=circle.grid.3x3 look="" label="Connecting…" action=Disconnect toggle="$ts down"
    # Soon connected.
    interval=',"interval":2'
    ;;
  NeedsLogin | NeedsMachineAuth)
    icon=circle.grid.3x3 look=warning label="Log in to Tailscale" action=Open toggle="open -a Tailscale"
    ;;
  "") icon=circle.grid.3x3 look=muted label="Not running" action=Open toggle="open -a Tailscale" ;;
  *) icon=circle.grid.3x3 look=muted label=Disconnected action=Connect toggle="$ts up" ;;
esac

# The popup opens with the details read last while Tailscale's status and IP are still the same.
if [ -r "$cache" ] && { IFS= read -r readWith && IFS= read -r cached; } < "$cache" && [ "$readWith" = "$label $ip" ]; then
  printf '%s%s}\n' "${cached%\}}" "$interval"
  exit 0
fi

tooltip=$label
ipField=""
if [ -n "$ip" ]; then
  tooltip="Connected · $ip"
  ipField=",\"ip\":\"$ip\""
fi
[ -n "$state" ] || tooltip="Tailscale is not running"
printf '{"text":"","icon":"%s","state":"%s","tooltip":"%s","fields":{"symbol":"%s","status":"%s",' \
  "$icon" "$look" "$tooltip" "$icon" "$label"
printf '"action":"%s","toggle":"%s"%s},"lists":{}%s}\n' "$action" "$toggle" "$ipField" "$interval"
