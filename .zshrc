# Preserve the host locale; Linux may not have en_US.UTF-8 generated.
if [[ "$OSTYPE" == darwin* ]]; then
  export LANG="${LANG:-en_US.UTF-8}"
else
  export LANG="${LANG:-C.UTF-8}"
fi

# Keybinds
bindkey -v
bindkey ^R history-incremental-search-backward
bindkey ^S history-incremental-search-forward
setopt prompt_subst

# Native packages installed by mise (or Homebrew).
for prefix in /opt/homebrew /home/linuxbrew/.linuxbrew; do
  if [[ -d "$prefix/bin" ]]; then
    path=("$prefix/bin" "$prefix/sbin" $path)
    fpath=("$prefix/share/zsh/site-functions" $fpath)
    break
  fi
done
unset prefix

export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export HOMEBREW_NO_AUTO_UPDATE=1
export AWS_SDK_LOAD_CONFIG=1
export PYTHON=python3

# User-installed commands; the Oh My Zsh mise plugin below selects managed tool versions.
path=("$HOME/.local/bin" "$HOME/.scripts" "$HOME/.cargo/bin"
      "$HOME/.composer/vendor/bin" "$HOME/go/bin" $path)
if [[ "$OSTYPE" == darwin* ]]; then
  export PNPM_HOME="$HOME/Library/pnpm"
else
  export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
fi
path=("$PNPM_HOME" $path)

if [[ -d "$HOME/.config/herd-lite/bin" ]]; then
  path=("$HOME/.config/herd-lite/bin" $path)
  export PHP_INI_SCAN_DIR="$HOME/.config/herd-lite/bin:${PHP_INI_SCAN_DIR:-}"
fi

if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

if (( $+commands[code] )); then
  export EDITOR=code
else
  export EDITOR=nvim
fi

# Oh My Zsh initializes completions, including Docker when installed.
[[ -d "$HOME/.docker/completions" ]] && fpath=("$HOME/.docker/completions" $fpath)
export ZSH="$HOME/.oh-my-zsh"
# Starship draws the prompt, initialized below, so Oh My Zsh loads no theme.
export ZSH_THEME=""
# The mise plugin activates mise, which replaces fnm, SDKMAN shell activation,
# and per-project environment hooks. It also regenerates mise's completion
# whenever the binary changes, such as after `mise self-update`.
plugins=(git mise)
[[ -s "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# Avoid auto cd
setopt noautocd

# Aliases
alias vim="nvim"

alias lzg="lazygit"

alias gck="git checkout"
alias gcp="git cherry-pick"
alias gca="git commit --amend"
alias glg="git log    --graph --oneline"
alias gsp="git status --porcelain"

alias zshconfig="vim $HOME/.zshrc"
alias vimconfig="vim $HOME/.config/nvim/init.lua"
alias ghosttyconfig="vim $HOME/.config/ghostty/config"

# Remote hosts' startup summary.
if [[ "$HOST" == (forge|atlas) ]] && (( $+commands[fastfetch] )); then
  fastfetch
fi

# Prompt. Initialize after Oh My Zsh.
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# Machine-local settings and secrets, such as AWS_BEARER_TOKEN_BEDROCK, which
# `mise bootstrap` renders into ~/.claude/settings.json. Not tracked here.
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
