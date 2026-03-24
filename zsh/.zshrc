export TERM=xterm-256color

# Enable Powerlevel10k
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Load plugin manager (zinit)
ZINIT_HOME="$HOME/.local/share/zinit/zinit.git"
if [ ! -d "$ZINIT_HOME" ]; then
  mkdir -p "$(dirname $ZINIT_HOME)"
  git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

source "${ZINIT_HOME}/zinit.zsh"

# Install plugins
zinit ice depth=1; zinit light romkatv/powerlevel10k
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light jeffreytse/zsh-vi-mode

# Autoload completions
autoload -U compinit && compinit

# History settings
HISTSIZE=5000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase

setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Colors for completions
zstyle ':completions:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completions:*' list-colors '${(s.:.)LS_COLORS}'

# Source powerlevel 10k config
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

################
# Core PATH
################
export PATH="$HOME/.local/bin:$PATH"
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:$PATH"

export VISUAL=nvim
export EDITOR="$VISUAL"

################
# Aliases
################
alias lg="lazygit"
alias ee="exit"
alias gl="git log --decorate --oneline --graph"
alias ls="ls --color"
alias ll="ls -la"
alias vim="nvim"
alias ta="tmux attach"
alias tk="tmux kill-session"
alias tl="tmux list-session"
alias ldk='lazydocker'
alias gacp="[ -d .git ] && git add . && git commit && git pull && git push"
alias gacpl="[ -d .git ] && git add . && git commit -m 'update' && git pull && git push"
alias n='SCRIPT=$(jq -r ".scripts | keys[]" package.json | fzf --prompt="Select a script: ") && [ -n "$SCRIPT" ] && npm run "$SCRIPT"'
alias reload="source ~/.zshrc"

# Fzf (Fuzzy Finder)
export FZF_DEFAULT_OPTS='--layout=reverse --border --preview-window=wrap --height=40%'
eval "$(fzf --zsh)" 2>/dev/null
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# Nvm (Node Version Manager)
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

################
# Functions
################
unalias s 2>/dev/null
s() {
    if [ $# -eq 0 ]; then
        host=$(grep "^Host " ~/.ssh/config |
               grep -v "[*?]" |
               sed 's/Host //' |
               tr ' ' '\n' |
               fzf --height 40% --reverse)
        if [ -n "$host" ]; then
            command ssh "$host"
        fi
    else
        command ssh "$@"
    fi
}
alias s="s"

unalias p 2>/dev/null
p() {
  local dir
  dir=$(find ~/projects/ -maxdepth 1 -type d | fzf)
  if [ -n "$dir" ]; then
    cd "$dir"
  fi
}
alias p="p"

unalias gsw 2>/dev/null
gsw() {
  local branch
  branch=$(git branch --all --color=never | sed 's/^..//' | grep -v 'HEAD' | sort -u | fzf --prompt="Switch to branch: ")
  if [[ -n "$branch" ]]; then
    branch=${branch#remotes/origin/}
    git switch "$branch"
  fi
}
alias gsw="gsw"

unalias v 2>/dev/null
v() {
    local vaults
    vaults=(~/vaults/*(/))
    if (( ${#vaults[@]} == 0 )); then
        echo "No vaults found in ~/vaults/"
        return 1
    elif (( ${#vaults[@]} == 1 )); then
        cd "${vaults[1]}" || return
    else
        local dir
        dir=$(printf "%s\n" "${vaults[@]}" | fzf) || return
        cd "$dir" || return
    fi
    vim
}
alias v="v"

################
# Drop-in configs (~/.zshrc.d/*.zsh)
################
if [ -d "$HOME/.zshrc.d" ]; then
  for f in "$HOME/.zshrc.d"/*.zsh(N); do
    source "$f"
  done
fi

# Dotfiles status check
if [[ $- == *i* ]]; then
  (
    DOTFILES_DIR="$HOME/projects/dotfiles"
    if [ -d "$DOTFILES_DIR/.git" ]; then
      cd "$DOTFILES_DIR"

      # Check for uncommitted changes
      if ! git diff --quiet 2>/dev/null || ! git diff --cached --quiet 2>/dev/null || [ -n "$(git ls-files --others --exclude-standard 2>/dev/null)" ]; then
        echo "\033[1;33m[dotfiles] uncommitted changes on this machine\033[0m"
      fi

      # Check if remote is ahead (uses last fetch, no network call)
      git fetch --quiet origin main 2>/dev/null &!
      local_head=$(git rev-parse HEAD 2>/dev/null)
      remote_head=$(git rev-parse origin/main 2>/dev/null)
      if [ -n "$remote_head" ] && [ "$local_head" != "$remote_head" ]; then
        behind=$(git rev-list --count HEAD..origin/main 2>/dev/null)
        if [ "$behind" -gt 0 ] 2>/dev/null; then
          echo "\033[1;36m[dotfiles] $behind commit(s) behind remote — run: cd ~/projects/dotfiles && git pull\033[0m"
        fi
      fi
    fi
  )
fi

# Show neofetch on interactive login
if [[ $- == *i* ]] && command -v neofetch >/dev/null; then
    neofetch --off --color_blocks off
fi
