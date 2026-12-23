# ─── .zshrc ──────────────────────────────────────────────────────────────

# shellcheck disable=all

# non-interactive shells
[[ -o interactive ]] || return

# options
setopt HIST_IGNORE_DUPS   # ignore duplicates in history
setopt HIST_FIND_NO_DUPS  # ignore duplicates when searching
setopt HIST_IGNORE_SPACE  # ignore commands starting with a space
setopt HIST_REDUCE_BLANKS # remove parasite spaces
setopt SHARE_HISTORY      # share history between sessions

# history
HISTSIZE=10000
SAVEHIST=10000
HISTFILE="$HOME/.local/share/zsh/history"

# zsh folder
[[ -d ${HISTFILE:h} ]] || mkdir -p "${HISTFILE:h}"

# prompt
sky='#89dceb' red='#f38ba8' blue='#89b4fa' maroon='#eba0ac'
sapphire='#74c7ec' grey='#7f849c' mauve='#cba6f7'
if [[ "$OSTYPE" == darwin* ]]; then
  PROMPT="%B%(?.%F{$sky}.%F{$red})❱ %F{$blue}%~ $ %f%b"
else
  if [[ "$EUID" -eq 0 ]]; then 
    PROMPT="%F{$maroon}%n%F{$grey}@%F{$mauve}%m %F{$grey}%~ %F{$maroon}%(!.#.$) %f"
  else
    PROMPT="%F{$sapphire}%n%F{$grey}@%F{$mauve}%m %F{$grey}%~ %F{$sapphire}%(!.#.$) %f"
  fi
fi
unset maroon sky red blue sapphire grey mauve

# terminal title
[[ -n $SSH_CONNECTION ]] && _title_host='%n@%m: '
preexec() { print -n "\e]0;${(%)_title_host}${1%% *}\a" }
precmd()  { print -Pn "\e]0;${_title_host}%~\a" }

# autosuggestions
f=${HOMEBREW_PREFIX:-/usr}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -f $f ]] && source $f; unset f

# completion
autoload -Uz compinit && compinit -d "$HOME/.local/share/zsh/zcompdump"
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.local/share/zsh/zcompcache"
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' menu select

# ls colors
export CLICOLOR=1
export LSCOLORS=ExfxbxdxCxegedabagacad
unset LS_COLORS
command -v dircolors &>/dev/null && eval "$(dircolors -b)"

# completion colors
export LS_COLORS="${LS_COLORS:+$LS_COLORS:}di=1;38;2;137;180;250:ln=38;2;203;166;247:ex=1;38;2;166;227;161"
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}" 'ma=1;38;2;205;214;244;48;2;69;71;90'

# fzf colors
export FZF_DEFAULT_OPTS=" \
  --color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
  --color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
  --color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
  --color=selected-bg:#45475A \
  --color=border:#6C7086,label:#CDD6F4"

# envman
[[ -s "$HOME/.config/envman/load.sh" ]] && source "$HOME/.config/envman/load.sh"
typeset -U path

# create cache for fzf and zoxide
_cache_init() {
  local bin=${commands[$1]} out="$HOME/.local/share/zsh/init-$1.zsh"
  [[ -n $bin ]] || return
  [[ $out -nt $bin ]] || "$@" >| "$out" 2>/dev/null
  source "$out"
}

# aliases
[[ -f $HOME/.zsh_aliases ]] && source "$HOME/.zsh_aliases"

# ─── keybinding ──────────────────────────────────────────────────────────

# keep the space after a completion
ZLE_SPACE_SUFFIX_CHARS=$'&|'

# emacs mode
bindkey -e

# move
bindkey "\e[H"    beginning-of-line                 # Home
bindkey "\e[F"    end-of-line                       # End
bindkey '^[[1;5D' backward-word                     # Ctrl+Left
bindkey '^[[1;5C' forward-word                      # Ctrl+Right

# delete
bindkey "\e[3~"   delete-char                       # Del
bindkey '^H'      backward-kill-word                # Ctrl+Backspace
bindkey '^[[3;5~' kill-word                         # Ctrl+Del

# history
bindkey "\e[5~"   history-beginning-search-backward # PgUp
bindkey "\e[6~"   history-beginning-search-forward  # PgDn

# completion
bindkey '^[[Z'    reverse-menu-complete             # Shift+Tab

# ─── syntax highlighting (must stay last) ────────────────────────────────
f=${HOMEBREW_PREFIX:-/usr}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
[[ -f $f ]] && source $f; unset f
