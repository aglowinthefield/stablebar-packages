#!/bin/sh

# StableBar releases without STABLEBAR_STATE_DIR keep the choice beside the configuration.
saved="${STABLEBAR_STATE_DIR:-$CONFIG_DIR}/amphetamine-duration"
# Versions before 1.2.4 always did. Once this Mac has its own choice, a file there is another Mac's.
if [ ! -f "$saved" ] && [ -f "$CONFIG_DIR/amphetamine-duration" ]; then
  mv "$CONFIG_DIR/amphetamine-duration" "$saved" 2>/dev/null || true
fi

selected=$DURATION
if [ -f "$saved" ]; then
  read -r savedDefault selectedDuration < "$saved"
  [ "$savedDefault" != "$DURATION" ] || selected=$selectedDuration
fi
printf '%s\n' "$selected"
