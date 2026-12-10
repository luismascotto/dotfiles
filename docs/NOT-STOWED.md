# Intentionally not in this repo

Caches, sessions, secrets, and machine-local junk. Reinstall the app; do not copy these.

## Never (secrets)
- `~/.gitconfig.local` (real `user.name` / `user.email`; the stowed `.gitconfig` only has placeholders)
- `~/.ssh/` private keys, `known_hosts`
- `~/.gnupg/`
- `~/.config/rclone/rclone.conf` (Google Drive token)
- `~/.config/sublime-text/Packages/User/SyncSettings.sublime-settings` (GitHub PAT)
- `~/.hermes/.env`, `auth.json`, `state.db`, sessions, logs, cache
- Chrome / Cursor / VS Code `Cache`, `Cookies`, `History`, `globalStorage`, `workspaceStorage`
- `~/.cursor/` agent state, plans, hooks that point at this machine

## Never (bloat)
- `~/.cache/`, `~/.npm/`, `~/.nvm/`, `~/.cargo/`, `~/.rustup/`, `~/.nuget/`
- `~/.oh-my-zsh/` (clone it: `sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"`)
- `~/.config/google-chrome/` (~2G)
- `~/.config/Code/` and `~/.config/Cursor/` except `User/settings.json` + `keybindings.json`
- `~/.config/obsidian/` Electron profile (vaults live elsewhere)
- `~/.config/herdr/` logs, sockets, `session.json`
- Shell history: `.bash_history`, `.zsh_history`, `.zcompdump`
- qBittorrent / VLC / Transmission window state

## Reinstall, don't symlink
- NVM, Rustup, pipx, Flatpak, Snap
- Hermes Agent (`curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash`) then copy settings with `hermes config`, never the `.env`
- GNOME extensions themselves (settings are in `bootstrap/dconf/`)

## Maybe later (machine paths)
GTK bookmarks, HydraPaper, Superpaper, and Dolphin service-menu icons point at `/mnt/Dados`, `/mnt/Code`. They are in the repo because you use those mounts; on a machine without them, edit after stow.
