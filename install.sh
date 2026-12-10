#!/usr/bin/env bash
# Link packages into $HOME. Usage:
#   ./install.sh           # stow curated packages
#   ./install.sh --dconf   # also load GNOME settings (overwrites those keys)
#   ./install.sh --dry     # show what stow would do
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

mapfile -t PACKAGES < <(grep -vE '^\s*(#|$)' PACKAGES)

STOW=(stow --dir="$ROOT" --target="$HOME" --no-folding)

if [[ "${1:-}" == "--dry" ]]; then
  "${STOW[@]}" -n -v -R "${PACKAGES[@]}"
  exit 0
fi

# If a live file already exists and matches the package copy, remove it so
# stow can create the symlink. Never --adopt (that would overwrite the package
# with whatever happens to be in $HOME).
conflict=0
while IFS= read -r -d '' src; do
  src="${src#./}"
  pkg="${src%%/*}"
  rel="${src#"$pkg"/}"
  dest="$HOME/$rel"
  if [[ -L "$dest" ]]; then
    continue
  fi
  if [[ -f "$dest" ]]; then
    if cmp -s "$src" "$dest"; then
      rm -f "$dest"
    else
      echo "CONFLICT $dest differs from $src" >&2
      conflict=1
    fi
  elif [[ -e "$dest" ]]; then
    echo "CONFLICT $dest exists and is not a regular file" >&2
    conflict=1
  fi
done < <(find "${PACKAGES[@]}" -type f -print0)

if [[ "$conflict" -ne 0 ]]; then
  echo "Fix conflicts, then re-run." >&2
  exit 1
fi

"${STOW[@]}" -R "${PACKAGES[@]}"
echo "stowed: ${PACKAGES[*]}"

if [[ "${1:-}" == "--dconf" ]]; then
  echo "loading curated dconf keys…"
  dconf load /org/gnome/desktop/interface/            < bootstrap/dconf/interface.ini
  dconf load /org/gnome/desktop/input-sources/        < bootstrap/dconf/input-sources.ini
  dconf load /org/gnome/desktop/wm/keybindings/       < bootstrap/dconf/wm-keybindings.ini
  dconf load /org/gnome/desktop/peripherals/mouse/    < bootstrap/dconf/mouse.ini
  dconf load /org/gnome/desktop/peripherals/keyboard/ < bootstrap/dconf/keyboard.ini
  dconf load /org/gnome/mutter/                       < bootstrap/dconf/mutter.ini
  dconf load /org/gnome/shell/extensions/tiling-assistant/     < bootstrap/dconf/tiling-assistant.ini
  dconf load /org/gnome/shell/extensions/just-perfection/      < bootstrap/dconf/just-perfection.ini
  dconf load /org/gnome/shell/extensions/clipboard-indicator/  < bootstrap/dconf/clipboard-indicator.ini
  dconf load /org/gnome/shell/extensions/date-menu-formatter/  < bootstrap/dconf/date-menu-formatter.ini
  dconf load /org/gnome/shell/extensions/panel-date-format/    < bootstrap/dconf/panel-date-format.ini
  dconf load /org/gnome/shell/extensions/dash-to-panel/        < bootstrap/dconf/dash-to-panel.ini
  dconf load /org/gnome/settings-daemon/plugins/media-keys/    < bootstrap/dconf/media-keys.ini
  dconf load /org/gnome/shell/keybindings/            < bootstrap/dconf/shell-keybindings.ini
  dconf load /org/gnome/nautilus/                     < bootstrap/dconf/nautilus.ini
  dconf write /org/gnome/shell/enabled-extensions "$(cat bootstrap/dconf/enabled-extensions.txt)"
  echo "dconf loaded (dash-to-panel monitor IDs may need a retouch on new hardware)"
fi
