# Set up a Mac for development

This repo sets up Zsh, Powerlevel10k, Git, Ghostty, LazyVim and Node. The full install also adds Docker Desktop, Go, Rust, Kubernetes tools, database clients and cloud utilities.

## Start on a new Mac

1. Open Terminal as your regular user. Run `xcode-select --install` and wait for the installer to finish.
2. Install [Homebrew](https://brew.sh/) for your Mac’s native architecture. Follow the installer’s shell instructions.
3. Clone into an unused directory. Keep the checkout in place because your shell and editor will link to it. If you already have this checkout, use [Update an existing Mac](#update-an-existing-mac).

```sh
git clone https://github.com/raffayshahid/dotfiles-omz.git ~/dotfiles
cd ~/dotfiles
./bootstrap --dev
```

Use `./bootstrap` for the smaller [base install](Brewfile). The `--dev` option adds [these packages](Brewfile.dev). Approve any macOS installer prompts. Save the printed rollback path if you have existing settings, especially an existing Neovim directory.

4. Open **Ghostty** from Applications. Run the following commands there. The first shell may take a moment while Zinit downloads plugins and Powerlevel10k sets up gitstatus.

```sh
cd ~/dotfiles
./bootstrap --check
```

Look for `Ghostty configuration valid`, paths beside the installed tools and `status --short --branch` on the last line. Docker can show as missing on the base install. The check reports missing tools without installing them.

## Ghostty

Ghostty follows the macOS appearance with GitHub Light and Dark Default themes. It uses JetBrains Mono Nerd Font Mono at 14 pt, an opaque background, a matching title bar, Option as Alt and a 10,000-line scrollback target.

| Shortcut | Action |
| --- | --- |
| ⌘T | New tab |
| ⌘D / ⌘⇧D | Split right / below |
| ⌘⌥ + arrow | Focus a neighboring pane |
| ⌥← / ⌥→ | Move by word in Zsh |
| ⌘⇧, | Reload configuration |

Edit `~/dotfiles/config/ghostty/config` and run `/Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config` before reloading. Open a new window for title bar and scrollback changes. If settings look different, check for overrides in `~/Library/Application Support/com.mitchellh.ghostty/`.

**Moving from iTerm2?** After pulling, run `./bootstrap` to install Ghostty and link the config. The installer retires the old checkout’s dangling profile link and leaves other profiles alone. Open Ghostty and test your prompt, shortcuts and Neovim before quitting iTerm2. The installer leaves app removal to you. The old custom ⌘⇧D binding now uses Ghostty’s split action.

### Make Ghostty the default

On each Mac, choose **Set Ghostty as Default Terminal App** in Ghostty and confirm the macOS prompt. This sets the handler for Unix executables. In Finder, use **Services → New Ghostty Window Here** on a folder. Apps that explicitly launch Apple Terminal can still open it.

**VS Code and Cursor** use `Ghostty.app` for external terminals. In local workspaces, press **Control + backtick** or **Control + Shift + backtick** from the editor, or use the Explorer or Source Control repository menu. To test, run **Open New External Terminal** from the Command Palette and check `pwd` in Ghostty.

The integrated panel still uses Zsh. Use **View → Terminal** for the embedded shell. Remote sessions and focused terminal panels keep their usual shortcuts. Tasks, debugging and agent commands can use their own terminals.

If you have existing editor settings, merge the four `terminal.*` entries from [Cursor settings](config/cursor/settings.json) and both [shortcut rules](config/cursor/keybindings.json) into each editor’s user settings and keyboard shortcuts JSON. The installer only creates missing files.

## Finish setup

- **Git** — Set your identity locally, replacing both example values. Run `gh auth login` for GitHub access.

  ```sh
  git config --global user.name "Your Name"
  git config --global user.email "you@example.com"
  gh auth login
  git st
  ```

- **Neovim** — Run `nvim`, let the plugins install, then run `:Lazy restore` to apply the lockfile. Use `:checkhealth` for optional dependencies and `:Lazy check` for updates.
- **Docker** — Open Docker Desktop and complete its setup. Run `docker info` and `docker compose version`. If the CLI is missing after an update, confirm the app is in `/Applications/Docker.app` and run `~/dotfiles/bootstrap --docker-links`.
- **VS Code and Cursor** — Install either editor separately. For VS Code, enable the `code` shell command from the Command Palette, then install the selected themes, formatters and tools with the command below.

  ```sh
  while IFS= read -r id; do code --install-extension "$id"; done < ~/dotfiles/config/vscode/extensions.txt
  ```

The initial Node toolchain uses Node 26.15.1, npm 12.2.3, Corepack 0.37.0 and pnpm 12.30.1. An existing nvm default stays in place. Homebrew packages and Zinit plugins can change upstream. Project-specific mise versions belong in each project. Install macFUSE and SSHFS separately if needed.

## Where settings live

**Live settings** use symlinks or a Git include. Edits in the checkout take effect when you reload the tool. The installer backs up conflicting paths, including the entire previous `~/.config/nvim` directory.

| Tool | Files in this repo |
| --- | --- |
| Zsh and prompt | `.zshenv`, `.zprofile`, `.zshrc`, `.p10k.zsh` |
| Git defaults and aliases | [git.inc](git.inc) adds `git st`, `git graph`, `git staged` and `git last` |
| Ghostty | [config/ghostty/config](config/ghostty/config) → `~/.config/ghostty/config` |
| LazyVim and plugin lockfile | [nvim/](nvim/) |

**App settings** are copied only when missing. Apps can rewrite these files and store private information in them. Existing files and symlinks stay untouched, even after a pull.

| Templates | Destination on the Mac |
| --- | --- |
| [Git ignore](config/git/ignore) | `~/.config/git/ignore` |
| [GitHub CLI](config/gh/config.yml) | `~/.config/gh/config.yml` |
| [btop](config/btop/btop.conf) | `~/.config/btop/btop.conf` |
| [Docker builder cache](config/docker/daemon.json) | `~/.docker/daemon.json` |
| [K9s preferences and aliases](config/k9s/) | `~/Library/Application Support/k9s/` |
| [VS Code settings and keybindings](config/vscode/) | `~/Library/Application Support/Code/User/` |
| [Cursor settings and keybindings](config/cursor/) | `~/Library/Application Support/Cursor/User/` |

Keep private shell overrides in `~/.zshrc.local`. Sign in to services on each Mac. Keep keys, tokens, account files, Git identity, cloud profiles, Kubernetes contexts and Docker credentials outside this repo.

## Update an existing Mac

Start with a clean working tree. Review any local changes before pulling.

```sh
cd ~/dotfiles
git status --short
git pull --ff-only
./bootstrap --link
./bootstrap --check
```

Use `--link` to refresh links and add missing settings without installing packages. Use `--dev` to pick up new packages too. Use `--shell-only` to install the shell and Node baseline and apply settings without running Homebrew.

To share a preference from an app, compare the local file with its template and edit only the portable fields in the repo. For example, to share a VS Code change, run these commands from `~/dotfiles`. Review the diff locally before committing.

```sh
diff -u config/vscode/settings.json "$HOME/Library/Application Support/Code/User/settings.json"
nvim config/vscode/settings.json
git add -p config/vscode/settings.json
git diff --cached
git commit -m "Update VS Code preferences"
git push origin main
```

On other Macs, merge the desired changes into existing app files manually. The installer will preserve them.

## Undo a run

Run the exact `restore` path printed by the installer under `~/dotfiles-backup/setup.XXXXXXXX/`. For multiple runs, start with the newest. It restores replaced links and files, removes the Git include added by that run and removes newly copied files only if they still match the templates. Installed packages and edits in the checkout remain.
