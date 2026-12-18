# Mac development setup

Zsh with Zinit, Powerlevel10k, fzf and zoxide. Git defaults, an optional iTerm2 profile and LazyVim share the same checkout. Run as your normal macOS user.

## New Mac

Install Apple Command Line Tools with `xcode-select --install` and finish the installer. Install [Homebrew](https://brew.sh/) for your native architecture. If the repo is private, authenticate with GitHub first. Use a new destination if ~/dotfiles already exists.

```sh
git clone https://github.com/raffayshahid/dotfiles-omz.git ~/dotfiles
cd ~/dotfiles
./bootstrap --dev
./bootstrap --check
exec zsh -l
```

Use `./bootstrap` instead of `--dev` for just the terminal, editor, Git and Node tools. The full setup adds Docker Desktop, Go, Rust, Kubernetes, database and cloud tooling. Some casks require macOS approval. Open Docker Desktop and finish its first-run setup before using containers.

- Select **Developer** from iTerm2’s Profiles menu for JetBrains Mono Nerd Font 14, Option as Esc and 10,000 lines of scrollback. Existing profiles and the default stay intact.
- On the first interactive shell, Zinit downloads plugins and Powerlevel10k may provision gitstatus. Give them time to finish. The first Neovim launch installs plugins. Use `:Lazy restore` to apply the committed lockfile, `:Lazy check` for updates and `:checkhealth` for optional dependencies.
- Set your Git name and email on each Mac, run `gh auth login` and sign into any other services you use. No credentials, SSH keys, Git identity, Docker data, local clusters or cloud profiles are included. Keep private shell settings in ~/.zshrc.local.
- Node 26.15.1, npm 12.2.3, Corepack 0.37.0 and pnpm 12.30.1 form the initial toolchain. An existing nvm default stays in place. Homebrew and Zinit packages follow upstream releases, so this reproduces the configuration rather than a frozen OS image.
- macFUSE and SSHFS are optional and excluded because they need separate OS permissions. Install only if needed. Project-specific mise versions stay in the project.

## Maintenance

- `./bootstrap --link` only links settings, configures the Git include and repairs Docker CLI links. It backs up conflicting files and **the complete existing Neovim config directory** under ~/dotfiles-backup before linking. The linked files are live, so review `git diff` before committing. Use `git pull --ff-only` to update a clean checkout.
- `./bootstrap --shell-only` skips Homebrew, installs the shell tools and Node baseline, and links configuration. Use `--link` to avoid reinstalling global npm tools.
- `./bootstrap --docker-links` repairs user-level links after Docker updates. It leaves system-owned links alone. If Docker changes its app location, check /Applications/Docker.app first.
- `./bootstrap --check` prints tool paths and checks the Git include. Git shortcuts are `git st`, `git graph`, `git staged` and `git last`.
- To undo, run the **restore** script printed during installation, newest backup first. It restores replaced paths and removes the Git include added by that run. Installed packages and changes you made in the repo remain. Do not remove the checkout while configuration is linked.
