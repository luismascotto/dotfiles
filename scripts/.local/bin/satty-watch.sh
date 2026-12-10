#!/bin/bash
DIR="$HOME/Pictures/Screenshots"
PAUSE_FILE="/tmp/satty-watch.pause"
mkdir -p "$DIR"

inotifywait -m -e close_write --format '%w%f' "$DIR" | while read -r FILE; do
  # Skip if paused, not a PNG, or already an edited file
  if [[ -f "$PAUSE_FILE" || "$FILE" != *.png || "$FILE" == *-edited.png ]]; then
    continue
  fi

  OUT="${FILE%.png}-edited.png"

  # Run Satty in a subshell: wait for you to finish editing, then delete the raw file
  (
    flatpak run org.satty.Satty \
      -f "$FILE" \
      --copy-command wl-copy \
      --output-filename "$OUT" \
      --early-exit
    rm -f "$FILE"
  ) &
done
