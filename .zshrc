typeset -U path PATH fpath FPATH
export PNPM_HOME="${PNPM_HOME:-$HOME/Library/pnpm}"
[[ -n $HOMEBREW_PREFIX && -d $HOMEBREW_PREFIX/opt/rustup/bin ]] && path=("$HOMEBREW_PREFIX/opt/rustup/bin" $path)
path=("$HOME/.local/bin" "$HOME/.local/share/mise/shims" "$PNPM_HOME/bin" "$PNPM_HOME" "${CARGO_HOME:-$HOME/.cargo}/bin" $path)
# Prefer the stable app path over Docker Desktop's temporary CLI links.
docker_resources=/Applications/Docker.app/Contents/Resources
if [[ -x $docker_resources/bin/docker ]]; then
  # Desktop can rewrite its plugin links to a path that disappears on reboot.
  if [[ -L ~/.docker/cli-plugins/docker-desktop && ! -e ~/.docker/cli-plugins/docker-desktop ]]; then
    dot_setup="${${(%):-%x}:A:h}/bootstrap"
    [[ -x $dot_setup ]] && "$dot_setup" --docker-links
    unset dot_setup
  fi
  # Keep Homebrew kubectl first, without shadowing it with Docker's copy.
  path=("$HOME/.local/share/dotfiles/bin" $path "$docker_resources/bin")
fi
unset docker_resources
[[ -n $HOMEBREW_PREFIX ]] && fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
(( $+commands[nvim] )) && export EDITOR=nvim VISUAL=nvim
export BRAINTRUST_BT_BIN="${BRAINTRUST_BT_BIN:-$HOME/.cache/notion-braintrust/bin/bt}"

HISTFILE="$HOME/.zsh_history"
HISTSIZE=30000
SAVEHIST=20000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_REDUCE_BLANKS
setopt HIST_IGNORE_SPACE EXTENDED_HISTORY AUTO_CD INTERACTIVE_COMMENTS
setopt AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
bindkey -e

zstyle ':completion:*' menu select
zstyle ':completion:*' verbose yes
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}%d%f'
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*:' group-order options commands subcommands executables directories aliases functions builtins
zstyle -e ':autocomplete:*:*' list-lines 'reply=( $(( LINES > 8 ? LINES - 5 : 3 )) )'
zstyle ':autocomplete:*' min-input 1
zstyle ':autocomplete:*' delay 0.05
zstyle ':autocomplete:*' timeout 2

export ZINIT_HOME="$HOME/.local/share/zinit/zinit.git"
if [[ -r "$ZINIT_HOME/zinit.zsh" ]]; then
  source "$ZINIT_HOME/zinit.zsh"
  zinit light marlonrichert/zsh-autocomplete
  zinit light zsh-users/zsh-autosuggestions
else
  autoload -Uz compinit && compinit
fi

export NVM_DIR="$HOME/.nvm"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  if [[ -o login ]]; then
    path=("${(@)path:#${NVM_DIR}/versions/node/*/bin}")
  fi
  # Fast path for node and exact version aliases. Other aliases use nvm's resolver.
  local_default=""
  [[ -r $NVM_DIR/alias/default ]] && local_default=$(<$NVM_DIR/alias/default)
  if [[ -o login && ! -f .nvmrc && ( $local_default == node || $local_default == <->.<->.<-> ) ]]; then
    () {
      setopt localoptions numericglobsort
      local -a bins=("$NVM_DIR"/versions/node/v<->.<->.<->/bin/node(N*))
      if [[ $local_default != node ]]; then
        bins=("$NVM_DIR"/versions/node/v$local_default/bin/node(N*))
      fi
      if (( $#bins )); then
        export NVM_BIN=${bins[-1]:h} NVM_INC=${bins[-1]:h:h}/include/node
        path=("$NVM_BIN" $path)
      fi
    }
    source "$NVM_DIR/nvm.sh" --no-use
  else
    source "$NVM_DIR/nvm.sh"
  fi
  unset local_default
fi

alias c=clear
(( $+commands[lazygit] )) && alias lg=lazygit
(( $+commands[lazydocker] )) && alias lzd=lazydocker
alias nb='notion boxy'
export CLICOLOR=1
export LSCOLORS="GxFxCxDxBxegedabagaced"
alias grep='grep --color=auto'
alias diff='diff --color=auto'

# ---------- Modern file listings (eza) ----------
if (( $+commands[eza] )); then
    alias ls='eza --icons=auto --color=auto --group-directories-first'
    alias l='eza -la --icons=auto --color=auto --group-directories-first --git'
    alias ll='eza -l --icons=auto --color=auto --group-directories-first --git'
    alias la='eza -a --icons=auto --color=auto --group-directories-first'
    alias lt='eza --tree --level=2 --icons=auto --color=auto --group-directories-first'
fi

# zsh-autocomplete may defer compinit until the first prompt.
autoload -Uz add-zsh-hook
_user_shell_integrations() {
  (( $+functions[compdef] )) || return 0
  add-zsh-hook -d precmd _user_shell_integrations

  if (( $+functions[zinit] )); then
    # Homebrew supplies gh completions through fpath.
    local snippet
    for snippet in git kubectl docker alias-finder brew colored-man-pages; do
      zinit snippet "OMZP::$snippet"
    done
    if (( $+commands[rustup] )) && [[ ! -s "$ZSH_CACHE_DIR/completions/_rustup" ]]; then
      zinit snippet OMZP::rust
    fi
    zinit cdreplay -q
  elif (( $+commands[kubectl] )); then
    source <(kubectl completion zsh)
  fi

  [[ -r "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"
  [[ ! -r ~/.zshrc.local ]] || source ~/.zshrc.local
  if (( $+commands[direnv] && ! $+functions[_direnv_hook] )); then
    eval "$(direnv hook zsh)"
  fi
  (( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
  (( $+commands[fzf] )) && source <(fzf --zsh)

  # Bind Ctrl-R after fzf. Leave Up and Down to zsh-autocomplete.
  if (( $+commands[atuin] )) && [[ -r "$HOME/.atuin/config.toml" || -r "$HOME/.config/atuin/config.toml" || -n ${ATUIN_HOME:-}${ATUIN_CONFIG_DIR:-} ]]; then
    eval "$(atuin init zsh)"
    ZSH_AUTOSUGGEST_STRATEGY=(history atuin)
  fi
  zmodload zsh/complist
  bindkey '^I' menu-select
  [[ -n ${terminfo[kcbt]-} ]] && bindkey "$terminfo[kcbt]" menu-select
  (( ! $+functions[zinit] )) || zinit light zdharma-continuum/fast-syntax-highlighting
}
add-zsh-hook precmd _user_shell_integrations

# Browse TLDR pages without executing the commands they describe.
function tl() {
  local page
  if ! (( $+commands[tldr] && $+commands[fzf] )); then
    print -u2 'tl requires tealdeer and fzf. Install with brew install tealdeer fzf.'
    return 1
  fi

  page=$(tldr --list | fzf \
    --layout=reverse --border --no-multi \
    --prompt='📚 TLDR > ' --query="$*" \
    --preview='tldr --color always -- {}' \
    --preview-window='right:65%:wrap') || {
      [[ $? == 130 ]] && return 0
      return 1
    }
  [[ -n $page ]] && tldr -- "$page"
}

# Read the installed pages on demand, including Homebrew pages missing from apropos.
function fman() {
  emulate -L zsh
  local entry
  local -a dirs
  if ! (( $+commands[fzf] && $+commands[bat] )); then
    print -u2 'fman requires fzf and bat. Install with brew install fzf bat.'
    return 1
  fi
  dirs=(${(s.:.)"$(manpath)"})
  entry=$(
    print -rl -- $^dirs/man*/*(N:t) |
      LC_ALL=C awk '
        { sub(/\.(gz|bz2|xz|Z)$/, "") }
        /^[^-[:space:]][^[:space:]]*\.[0-9nl][[:alnum:]]*$/ && !seen[$0]++ {
          section = $0
          sub(/^.*\./, "", section)
          sub(/\.[^.]+$/, "")
          print $0, section
        }' |
      fzf --layout=reverse --border --no-multi \
        --prompt='📖 MAN > ' --query="$*" \
        --preview='MANWIDTH=$FZF_PREVIEW_COLUMNS man {2} {1} | col -bx | bat --language=man --style=plain --color=always --paging=never' \
        --preview-window='right:65%:wrap' \
        --bind='shift-up:preview-up,shift-down:preview-down'
  ) || {
    [[ $? == 130 ]] && return 0
    return 1
  }
  [[ -n $entry ]] && man "${entry##* }" "${entry% *}"
}

function kube-where() {
  if (( $# )); then
    print -ru2 -- 'Usage: kube-where (inspects the current shell configuration)'
    return 2
  fi
  print -r -- "Kubeconfig files: ${KUBECONFIG:-$HOME/.kube/config}"
  command kubectl config view --minify --output='go-template=Context: {{index . "current-context"}}{{"\n"}}{{range .contexts}}Cluster: {{.context.cluster}}{{"\n"}}Namespace: {{if .context.namespace}}{{.context.namespace}}{{else}}default{{end}}{{"\n"}}{{end}}'
}

# Reattach to a named workspace without nesting tmux servers.
t() {
  local session=${1:-main}
  if [[ -x "$HOME/.config/tmux/workspace" ]]; then
    "$HOME/.config/tmux/workspace" restore "$session" || return
  fi
  if [[ -n $TMUX ]]; then
    tmux has-session -t "=$session" 2>/dev/null || tmux new-session -d -s "$session" || return
    tmux switch-client -t "=$session"
  else
    tmux new-session -A -s "$session"
  fi
}

(( $+commands[starship] )) && eval "$(starship init zsh)"
