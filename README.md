# Set up a Mac for development

This repo sets up Zsh, Starship, Git, Ghostty, tmux, LazyVim and Node. The full install also adds Docker Desktop, Go, Rust, Kubernetes tools, database clients and cloud utilities.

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

4. Open **Ghostty** from Applications. Run the following commands there. The first shell may take a moment while Zinit downloads plugins.

```sh
cd ~/dotfiles
./bootstrap --check
```

Look for `Ghostty configuration valid`, paths beside the installed tools and `status --short --branch` on the last line. Docker can show as missing on the base install. The check reports missing tools without installing them.

## Ghostty

Ghostty uses the Arizona Monsoon theme, JetBrains Mono Nerd Font Mono at 14 pt, an opaque background, a matching title bar, Option as Alt and a 10,000-line scrollback target.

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

## Starship and shell

The prompt uses [config/starship.toml](config/starship.toml): colored segments for the directory, Git status, language versions, AWS profile and region, Kubernetes context and namespace, and time. Kubernetes stays visible whenever a context is selected. An unconfigured namespace is omitted from the prompt; `kube-where` prints `default` explicitly. AWS appears when a profile or region is configured. Both modules read your local configuration. Per-command `--context`, `--kubeconfig` and AWS `--profile` flags can override the target shown by the prompt.

Starship allows up to 2 seconds for each external command so Git status has time to finish in large repositories. Edit the linked `~/.config/starship.toml` to change the layout or timeout. Starship replaces Powerlevel10k; the installer no longer installs or sources Powerlevel10k.

The shell keeps zsh-autocomplete, autosuggestions, syntax highlighting, Tab/Shift-Tab menus, fzf and zoxide. Completion-dependent integrations load at the first prompt after `compdef` is available. The `nb` alias runs `notion boxy`. The `kube-where` command prints the effective kubeconfig paths, context, cluster and namespace without contacting the cluster. pnpm and mise shims are included in `PATH`.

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

The initial Node toolchain uses Node 26.15.1, npm 12.2.3, Corepack 0.37.0 and pnpm 12.30.1. An existing nvm default stays in place. Zinit loads selected Oh My Zsh plugin snippets directly, so no Oh My Zsh installation is needed. Homebrew packages and unpinned plugins can change upstream. Project-specific mise versions belong in each project. Install macFUSE and SSHFS separately if needed. The installer leaves old `~/.oh-my-zsh` and `~/powerlevel10k` directories alone.

## tmux workspaces

Open a new login shell and run `t` for the **main** session or `t api` for a named session. Inside tmux, the same command switches sessions. Use simple names without dots or colons. Press **Ctrl+B**, release, then press a key below.

| Key | Action |
| --- | --- |
| `c` / `\|` / `-` | New window / split right / split below in the current folder |
| `h j k l` | Move left, down, up or right |
| `z` / `w` | Zoom a pane / choose a window |
| `[` then `v`, move, `y` | Select and copy to the macOS clipboard |
| `S` / `d` / `r` | Save layout / detach / reload tmux configuration |

Detach to leave processes running. After a restart, `t api` recreates the windows, pane layout and working directories saved at the last detach or manual save. It starts fresh shells. Save before rebooting and save editor buffers separately. Snapshots in `~/.local/state/dotfiles/tmux/` contain local paths, never commands or scrollback. An existing `~/.tmux.conf` can take precedence over the linked XDG config.

## Neovim

Run `nvim` from the project root. On first use, open a source file and let Mason finish installing tools. Use `:Mason` to check progress, `:checkhealth vim.lsp` to inspect attached servers and `:ConformInfo` to see formatters. Go tools require Go from the developer install.

| Files | Language server | Formatter |
| --- | --- | --- |
| Go | gopls | gofmt |
| TypeScript, JavaScript and React | ts_ls | Prettier |
| Python | Pyright | Ruff |
| YAML | yaml-language-server | Prettier |
| Dockerfile | docker-langserver | — |

Use `gd` to jump to a definition, `K` for hover, `Space c a` for code actions, `Space c f` to format and `Space c d` for line diagnostics. In a Git buffer, use `Space g H` to preview a change, `Space g h s` to stage it and `Space g h b` for line blame. Use `Space q s` to restore the editor session for the current directory.

## Caps Lock as Escape

Both `./bootstrap` and `./bootstrap --dev` run `./scripts/keyboard`. To apply the mapping alone, run that script from the repo. It maps Caps Lock to Escape immediately and registers a per-user LaunchAgent at login. Newly connected keyboards are checked every 30 seconds. The script preserves other HID mappings. The login screen before sign-in is outside its scope.

- Verify with `/usr/bin/python3 scripts/caps-escape.py --check` and `launchctl print "gui/$(id -u)/local.dotfiles.caps-escape"`.
- To stop the agent and restore the saved Caps mappings on attached keyboards, run `./scripts/keyboard --remove`. This is separate from the bootstrap link rollback. Settings configured in macOS Modifier Keys remain in effect.

## GitHub over hybrid post-quantum SSH

Enable once per Mac after GitHub accepts a dedicated authentication key. Use OpenSSH 9.9 or newer with `mlkem768x25519-sha256`. [OpenSSH explains the key exchange](https://www.openssh.org/pq.html). It combines ML-KEM and X25519 for transport. Ed25519 authenticates the Mac. Commit and tag signing settings stay unchanged.

1. Generate a fresh key only if the path is unused. Keep the private file on this Mac. If you set a passphrase, load the key with `ssh-add --apple-use-keychain ~/.ssh/id_ed25519_github_git` before setup.

   ```sh
   mkdir -p ~/.ssh
   ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_github_git -C "GitHub Git transport"
   pbcopy < ~/.ssh/id_ed25519_github_git.pub
   ```

2. Add the public key as an **Authentication Key** in [GitHub SSH settings](https://github.com/settings/ssh/new). For a first connection, run `ssh -T -i ~/.ssh/id_ed25519_github_git -o KexAlgorithms=mlkem768x25519-sha256 git@github.com`. Compare the host fingerprint with [GitHub’s published fingerprints](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints) before trusting it. GitHub’s success greeting normally exits with status 1.
3. From this repo, run `./scripts/github-ssh`. It tests authentication first, backs up existing SSH config before adding an include and enables [github.inc](github.inc) globally. Git rewrites standard `https://github.com/` remotes to SSH. The SSH rule requires hybrid key exchange for `github.com`. Other hosts, browser and API traffic are outside this rule.

   ```sh
   git remote get-url origin
   GIT_SSH_COMMAND='ssh -v' git ls-remote origin HEAD 2>&1 | grep -E 'kex: algorithm:|HEAD$'
   ```

   Expect `mlkem768x25519-sha256` and the remote HEAD hash. If the network blocks SSH or another account needs a different key, run `./scripts/github-ssh --disable` to remove the managed includes. Explicit SSH remotes remain SSH. The key stays registered until you revoke it on GitHub.

## Where settings live

**Live settings** use symlinks or a Git include. Edits in the checkout take effect when you reload the tool. The installer backs up conflicting paths, including the entire previous `~/.config/nvim` directory.

| Tool | Files in this repo |
| --- | --- |
| Zsh and prompt | `.zshenv`, `.zprofile`, `.zshrc`, [config/starship.toml](config/starship.toml) |
| Git defaults and aliases | [git.inc](git.inc) adds `git st`, `git graph`, `git staged` and `git last` |
| Ghostty | [config/ghostty/config](config/ghostty/config) → `~/.config/ghostty/config` |
| tmux | [config/tmux/tmux.conf](config/tmux/tmux.conf) and [scripts/tmux-workspace](scripts/tmux-workspace) |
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

Keep private shell overrides in `~/.zshrc.local`. The installer creates it from [config/zshrc.local.example](config/zshrc.local.example) only when missing and preserves existing files. It is loaded once at the first prompt after completions initialize, so local Notion completion commands can use `compdef`. The example enables rv and direnv when installed and shows where to add your local Notion search and completion settings. Sign in to services on each Mac. Keep keys, tokens, account files, Git identity, cloud profiles, Kubernetes contexts and Docker credentials outside this repo.

## Update an existing Mac

Start with a clean working tree. Review any local changes before pulling.

```sh
cd ~/dotfiles
git status --short
git pull --ff-only
./bootstrap --link
./bootstrap --check
```

Use `--link` to refresh links and add missing settings without installing packages. If Starship is missing, run `./bootstrap` to install the base packages before opening the new shell. Use `--dev` to pick up new packages too. Use `--shell-only` to install the shell and Node baseline and apply settings without running Homebrew; Starship must already be installed in that mode.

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
