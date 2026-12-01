export EDITOR=nvim
export VISUAL=nvim
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT='-c'
typeset -U path fpath

bindkey -e

zmodload -F zsh/files b:zf_mkdir b:zf_rm
ZCACHE=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
[[ -d $ZCACHE ]] || zf_mkdir -p $ZCACHE

HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt extended_history share_history hist_ignore_all_dups hist_save_no_dups hist_reduce_blanks hist_ignore_space hist_verify
setopt auto_cd auto_pushd pushd_ignore_dups interactive_comments

ZPLUGINS=${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins
plug() {
  local dir=$ZPLUGINS/${1:t}
  [[ -d $dir ]] || git clone --depth=1 -q "https://github.com/$1" "$dir"
  source "$dir/${1:t}.plugin.zsh"
}
plug-update() { for d in $ZPLUGINS/*(/); do git -C $d pull -q --ff-only && echo "ok ${d:t}"; done }

_cached() {
  (( $+commands[$1] )) || return
  local f=$ZCACHE/$1.zsh
  if [[ ! $f -nt $commands[$1] ]]; then
    "$@" 2>/dev/null >| $f || { zf_rm -f $f; return 1 }
  fi
  source $f
}

plug zsh-users/zsh-completions

autoload -Uz compinit
() {
  if (( $# )); then
    compinit -C -d $1
  else
    zf_rm -f $ZCACHE/zcompdump
    compinit -d $ZCACHE/zcompdump
  fi
} $ZCACHE/zcompdump(N.mh-24)

[[ -z $LS_COLORS ]] && (( $+commands[vivid] )) && export LS_COLORS=$(vivid generate catppuccin-mocha)

zstyle ':completion:*' rehash true
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' menu no
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':fzf-tab:*' switch-group '<' '>'

export CARAPACE_BRIDGES='zsh,fish,bash'
_cached carapace _carapace
_cached fzf --zsh

ZSH_AUTOSUGGEST_MANUAL_REBIND=1

plug Aloxaf/fzf-tab
plug hlissner/zsh-autopair
plug zsh-users/zsh-autosuggestions

typeset -g _tab_fallback=${${(z)"$(bindkey '^I')"}[2]:-expand-or-complete}
_tab_accept_or_complete() {
  if [[ -n $POSTDISPLAY ]]; then
    zle autosuggest-accept
  else
    zle $_tab_fallback
  fi
}
zle -N _tab_accept_or_complete
bindkey '^I' _tab_accept_or_complete

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^X^E' edit-command-line

alias grep='grep --color=auto'
(( $+commands[bat] ))  && alias cat='bat -pp'
(( $+commands[pnpm] )) && alias npm='pnpm'
if (( $+commands[eza] )); then
  alias ls='eza --group-directories-first'
  alias ll='eza -lah --git --group-directories-first'
fi

_cached zoxide init zsh

if (( $+commands[starship] )); then
  _cached starship init zsh
else
  PROMPT='%F{blue}%~%f %# '
fi

plug zdharma-continuum/fast-syntax-highlighting
