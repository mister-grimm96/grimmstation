#!/usr/bin/env bash

export XDG_RUNTIME_DIR="/run/user/$(id -u)"

HYPR_INSTANCE=""

for instance in "$XDG_RUNTIME_DIR"/hypr/*; do
  [[ -S "$instance/.socket.sock" ]] || continue

  signature="${instance##*/}"

  clients=$(hyprctl -i "$signature" clients -j 2>/dev/null) || continue

  if jq -e 'type == "array"' >/dev/null 2>&1 <<< "$clients"; then
    HYPR_INSTANCE="$signature"
    break
  fi
done

if [[ -z "$HYPR_INSTANCE" ]]; then
  notify-send "Window Switcher" "No active Hyprland instance"
  exit 1
fi

windows=$(hyprctl -i "$HYPR_INSTANCE" clients -j) || exit 1

selected=$(
    jq -r '
        .[]
        | [
            .address,
            (.class // "unknown"),
            (.title // "untitled"),
            (if .floating then "FLOATING" else "TILED" end)
        ]
        | @tsv
    ' <<< "$windows" |
    rofi -dmenu \
        -p "Window picker" \
        -theme-str 'window { width: 80%; margin: 10 0 0 10; }'
)


[[ -z "$selected" ]] && exit 0

window_address=$(cut -f1 <<< "$selected")

[[ "$window_address" =~ ^0x[0-9a-fA-F]+$ ]] || exit 1

result=$(
    hyprctl -i "$HYPR_INSTANCE" dispatch \
        "hl.dsp.focus({ window = \"address:$window_address\" })" 2>&1
)

if [[ "$result" != *"ok"* ]]; then
    notify-send "Window Switcher" "Failed to focus window: $result"
    exit 1
fi
