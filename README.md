# dotfiles

GNU Stow packages for `$HOME`. One directory per app. The tree inside a package is the same tree you want under `$HOME`.

```
dotfiles/git/.gitconfig          →  ~/.gitconfig
dotfiles/vscode/.config/Code/User/settings.json
                                 →  ~/.config/Code/User/settings.json
```

## Stow, in one page

Stow is a symlink farm. It does **not** copy files. It does **not** remember state between runs. You name a **package** (a subdirectory of this repo). Stow walks that package and creates relative symlinks in the **target** (`$HOME`).

| word | here |
|---|---|
| stow directory | `~/dotfiles` |
| target | `$HOME` |
| package | `git`, `bash`, `dolphin`, … |
| installation image | the paths *inside* the package, mirroring home |

Commands (run from `~/dotfiles`; `.stowrc` already sets `--target=$HOME --no-folding`):

```bash
./install.sh              # first time / restow everything in PACKAGES
stow git                  # one package
stow -D git               # remove that package's links
stow -R git               # restow one package
./install.sh --dry        # print actions, change nothing
```

**`--no-folding` is mandatory for `~/.config`.** Without it, if `~/.config` did not exist, Stow would replace the whole directory with a symlink to *one* package, and every other app's config would vanish into that package. Folding is a feature for `/usr/local`; it is a foot-gun for dotfiles.

**Do not `stow --adopt`.** Adopt moves the live `$HOME` file *into* the package. If the two differ, you silently overwrite the version-controlled copy. `install.sh` only deletes a live file when `cmp` says it is identical, then links.

**Do not `stow *`.** That would try to treat `bootstrap/` and `docs/` as packages. Use `PACKAGES` / `install.sh`.

Adding a new app:

```bash
mkdir -p newapp/.config/newapp
cp ~/.config/newapp/config.toml newapp/.config/newapp/
# edit PACKAGES, then:
./install.sh
# or, after the live file is gone/identical:
stow newapp
```

## Fresh machine

```bash
sudo apt install stow git
git clone git@github.com:luismascotto/dotfiles.git ~/dotfiles
cd ~/dotfiles
cp bootstrap/gitconfig.local.example ~/.gitconfig.local   # then put your name/email
./install.sh
# optional, overwrites GNOME keys (mouse left-handed, Super+e → Dolphin, tiling, …):
./install.sh --dconf
sudo apt install $(grep -vE '^\s*(#|$)' bootstrap/apt.txt)
# VS Code / Cursor extensions:
#   xargs -a bootstrap/vscode-extensions.txt code --install-extension
#   xargs -a bootstrap/cursor-extensions.txt cursor --install-extension
```

Then reinstall things that are not configs: Oh My Zsh, NVM, Rustup, Hermes, Flatpaks. See `docs/NOT-STOWED.md`.

GNOME settings live in dconf, not in files under `~/.config` (except a few apps). That is why they are dumps in `bootstrap/dconf/`, not a Stow package. `dash-to-panel.ini` embeds this machine's monitor IDs; on new hardware, open the extension prefs once.

## What is packaged

| package | why |
|---|---|
| `bash` | `.bashrc`, `.bash_aliases` (zoxide/fzf/eza/git helpers), `.profile` |
| `zsh` | `.zshrc` (Oh My Zsh). The OMZ tree itself is not stored. |
| `git` | `.gitconfig` (placeholders + `include ~/.gitconfig.local`) |
| `xcompose` | Windows-like US-intl compose (`´` + `c` → `ç`) |
| `locale` | `.pam_environment` (pt_BR formats, A4) |
| `flameshot` | screenshot defaults |
| `vscode` / `cursor` | `User/settings.json` (+ VS Code keybindings). No History/Cache. |
| `sublime` | `Packages/User` settings, keymaps, macros. **Not** SyncSettings (token). |
| `dolphin` | Dolphin/KIO rc + service menus (Cursor/VS Code/lazygit/subtitles/PeaZip) |
| `mimeapps` | default apps |
| `tiling-assistant` | layouts only (not session restore) |
| `gtk` | GTK3 bookmarks (`/mnt/Dados`, `/mnt/Code`, …) |
| `herdr` | `config.toml` theme only |
| `scripts` | `ptyxis-here`, `satty-watch.sh` |

## What stays out

Secrets, caches, browser profiles, editor globalStorage, Hermes `.env`/`auth.json`, SSH keys, rclone. Full list: `docs/NOT-STOWED.md`.
