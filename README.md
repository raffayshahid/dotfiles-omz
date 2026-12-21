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

Look for `Ghostty configuration valid`, paths beside the installed tools and `status --short --branch` on the last line. Docker, Lazydocker and K9s can show as missing on the base install. The check reports missing tools without installing them.

## macOS preferences

After bootstrap, run the first command from `~/dotfiles` to preview changes. Run the second only when you want to apply them. Routine installs and updates leave these macOS settings alone.

```sh
./scripts/macos
./scripts/macos --apply
```

The [preference profile](config/macos.json) records explicitly saved settings from macOS 27.0.1. Run as your own user without sudo. Close System Settings before applying. Sign out and back in when convenient to refresh settings that apps cache.

| Area | Examples |
| --- | --- |
| Finder | Icon view, path bar, sidebar and desktop drive visibility |
| Dock | Size 67, recent apps hidden and bottom-right hot corner |
| Keyboard | Key repeat 2, initial delay 15, automatic capitalization and period substitution |
| Trackpad | Tracking speed, click pressure, secondary click, scroll, pinch, rotate and swipe gestures for built-in and Bluetooth trackpads |

The script writes individual keys and verifies them. Host-specific gestures use the destination Mac’s current host. The profile excludes device identifiers, Dock app and folder lists, recent items, iCloud configuration and personal paths. It leaves unspecified settings at their existing values. Some gestures depend on hardware and macOS version. [Caps Lock as Escape](#caps-lock-as-escape) is managed separately.

**Undo changes.** Before writing, the script prints a restore command using a private backup in `~/dotfiles-backup/macos.*/before.json`. Run that exact command from the checkout, including after an interrupted apply. Restore removes keys that were previously unset and skips values changed since the run. Use the newest backup first. This is separate from the bootstrap link backup.

**Save future changes.** Adjust settings on your Mac, then run the following commands. Capture updates only keys already listed in the profile. If macOS stops storing a key explicitly, capture keeps its previous repo value and flags it for review.

```sh
./scripts/macos --capture
git diff -- config/macos.json
```

Review and commit the profile to share the changes. To test the script in a disposable preference domain, run `/usr/bin/python3 tests/macos.py`.

## Automatic Downloads sorting

Run these commands from `~/dotfiles`. The sorter is opt-in on each Mac. It never uploads files or inspects their contents.

```sh
./scripts/downloads             # Preview eligible files
./scripts/downloads --install   # Start now and at login
```

The installer uses Apple Command Line Tools to build and locally sign `~/Applications/Downloads Sorter.app`. Choose **Allow** when macOS asks for access to Downloads. The per-user LaunchAgent opens the background app every two minutes while signed in. It sorts only the top level of `~/Downloads` and waits at least two minutes after creation or a change. Expect a delay of about two to four minutes while awake.

To check the latest run, read `~/Library/Application Support/dotfiles/downloads/last-run.json`. A recent timestamp and `"error": null` indicate success. If blocked, check **System Settings → Privacy & Security → Files & Folders → Downloads Sorter**. No Full Disk Access is needed. Re-run `./scripts/downloads --install` after changing the sorter to update the installed copy. macOS may ask for access again.

The [filename rules](scripts/downloads) recognize pay and tax forms, receipts and invoices, travel and events, personal documents, career files and learning materials. File types route other items to Images, Installers, Media, Archives or Other documents. Names are only clues, so check the destination if a file is hard to find.

Folders, hidden files, links, likely credentials, common partial downloads, open files, empty files and unknown extensions stay put. A name collision leaves the incoming file in Downloads. The sorter never overwrites an existing file. For files you want to keep unsorted, put them in a folder such as `~/Downloads/Keep`.

- `./scripts/downloads --run` performs one pass with the same safety checks.
- `./scripts/downloads --stop` unloads the agent and removes its login item without moving files. The helper stays installed. To remove it, move `~/Applications/Downloads Sorter.app` to the Trash after stopping.
- `./scripts/downloads --undo` stops the agent and restores the latest nonempty batch. Run it again for earlier batches. If a file is missing, busy, replaced or blocked by a new file, resolve the conflict before retrying. Reinstall only when ready to resume sorting.
- Move records stay under `~/Library/Application Support/dotfiles/downloads/` and include filenames and file IDs. The repository contains no personal move history.
- Run `/usr/bin/python3 tests/downloads.py` to exercise the rules in a temporary directory.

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

## Security on each Mac

Run `./scripts/security` for a read-only local check of the firewall, FileVault, Time Machine destination and dedicated GitHub key. These settings require decisions or credentials on each Mac, so bootstrap leaves them alone.

### Firewall and disk encryption

Use **System Settings → Network → Firewall** or run `./scripts/security --firewall` in your own terminal and authenticate with macOS. This enables the application firewall while keeping existing app rules. Review **Options** and **General → Sharing** for services you no longer need. To see listening TCP processes visible to your user, run `lsof -nP -iTCP -sTCP:LISTEN`. A listener alone does not establish whether other devices can reach it. See [Apple’s firewall settings](https://support.apple.com/guide/mac-help/change-firewall-settings-on-mac-mh11783/mac).

Check **Privacy & Security → FileVault**. If you enable it, keep the recovery method somewhere you can access without this Mac.

### Encrypted Time Machine backup

1. Connect a dedicated external drive, ideally at least twice the size of the internal drive. Confirm its name and capacity. If macOS asks to erase it, stop until you have safely copied anything you need elsewhere.
2. Open **System Settings → General → Time Machine → Add Backup Disk**. Choose the external drive, select **Set Up Disk** and enable **Encrypt Backup**. Save the backup password somewhere accessible without the Mac.
3. Choose **Back Up Now** from the Time Machine menu. Keep the disk connected until the first backup finishes.
4. Check the latest successful backup in Time Machine and restore a disposable test file. A configured destination alone does not prove a backup is usable.

Follow [Apple’s Time Machine guide](https://support.apple.com/en-us/104984) for setup and recovery. Never put the backup password or recovery key in this repository.

### Protect the dedicated GitHub key

After [setting up GitHub SSH](#github-over-hybrid-post-quantum-ssh), run these commands in your own terminal. If upgrading the previous managed SSH config, the first command backs it up before enabling macOS Keychain and one-hour automatic agent loading for GitHub.

```sh
cd ~/dotfiles
./scripts/github-ssh
./scripts/security --protect-github
./scripts/security
```

The protection step targets only `~/.ssh/id_ed25519_github_git`. Enter a new, nonempty passphrase twice in the hidden `ssh-keygen` prompt and unlock the key for `ssh-add --apple-use-keychain`. Save your passphrase in a password manager. Never paste it into chat or a shell command. An already protected key skips the change and goes directly to Keychain enrollment. If enrollment fails after encryption, keep the new passphrase and run the protection command again.

The public key stays the same. The final authentication test contacts GitHub. Adding a passphrase cannot revoke earlier copies of a key. For suspected exposure, replace the key and revoke the old one. See [GitHub’s SSH agent guide](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent).

## Developer tools

Open a new login shell after bootstrap. The base Brewfile includes the first seven tools. The developer install adds Lazydocker, Docker Desktop and K9s.

| Tool | How to use it |
| --- | --- |
| LazyGit | Run `lg` in a repo or press `Space g g` in LazyVim. |
| Delta | `git diff`, `git log` and `git show` use Delta in a terminal. Use `git --no-pager diff` for plain output. |
| bat | Run `bat README.md` for highlighted source. The standard `cat` command stays unchanged. |
| Atuin | Press **Ctrl+R** to search. Enter places a result on the command line for review. Up and Down keep the existing shell behavior. |
| direnv | Review the project’s `.envrc` before running `direnv allow`. It can execute shell code. Use `direnv deny` to revoke approval. |
| Yazi | Run `yazi` to browse files in the terminal. Press `~` for help or `q` to quit. |
| [Tealdeer](https://docs.tealdeer.org/) | Run `tl` to browse or `tl kubectl cp` to filter. Use arrows to preview, Enter to print the page, or Esc to cancel. For direct lookup, run `tldr kubectl cp`. Bootstrap downloads the pages for offline use. Run `tldr --update` to refresh them. |
| Lazydocker | Start Docker Desktop, verify `docker context show` and run `lzd`. |
| K9s | Check `kube-where` first. Run `k9s --readonly` for inspection. Try `:po`, `:dp`, `:sts`, `:ds`, `:ev` and `:ing`. |

Run `fman` to browse installed manuals with colored previews, or start with a query like `fman kubectl cp`. The number beside each name is the manual section, so `printf 1` and `printf 3` open different pages. Use the arrow keys to select, Shift+Up or Shift+Down to scroll the preview, Enter to open the manual, or Esc to cancel. In the manual, press `/` to search or `q` to quit.

The [Atuin template](config/atuin/config.toml) starts with new commands only. It disables automatic sync, daemon startup, output capture and AI thread capture. The database stays on your Mac unless you configure sharing or sync yourself. The template filters leading spaces and common secret patterns. Filters can miss secrets, so use hidden prompts or a password manager. This does not change what other tools log. Existing Atuin configurations take precedence. Check `atuin info` to see the active paths.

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
| [Atuin preferences](config/atuin/config.toml) | `~/.atuin/config.toml` on a fresh install |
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

Run `./bootstrap --dev` after pulling new Brewfile entries. Use `--link` to refresh links and add missing settings without installing packages. If Starship is missing, run `./bootstrap` to install the base packages before opening the new shell. Use `--shell-only` to install the shell and Node baseline and apply settings without running Homebrew; Starship must already be installed in that mode.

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
