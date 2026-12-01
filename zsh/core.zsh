export EDITOR=nvim
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT='-c'
typeset -U path fpath

HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt extended_history share_history hist_ignore_all_dups hist_ignore_space hist_verify
setopt auto_cd auto_pushd pushd_ignore_dups interactive_comments

ZPLUGINS=${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins
zplug() {
  local dir=$ZPLUGINS/${1:t}
  [[ -d $dir ]] || git clone --depth=1 -q "https://github.com/$1" "$dir"
  source "$dir/${1:t}.plugin.zsh"
}
zplug-update() { for d in $ZPLUGINS/*(/); do git -C $d pull -q --ff-only && echo "ok ${d:t}"; done }

zplug zsh-users/zsh-completions

mkdir -p ~/.cache/zsh
autoload -Uz compinit && compinit -d ~/.cache/zsh/zcompdump

zstyle ':completion:*' rehash true
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' menu no
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':fzf-tab:*' switch-group '<' '>'

if (( $+commands[carapace] )); then
  export CARAPACE_BRIDGES='zsh,fish,bash'
  source <(carapace _carapace)
fi

zplug Aloxaf/fzf-tab
zplug hlissner/zsh-autopair
zplug zsh-users/zsh-autosuggestions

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

alias grep='grep --color=auto'
(( $+commands[bat] ))  && alias cat='bat -pp'
(( $+commands[pnpm] )) && alias npm='pnpm'

if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
else
  PROMPT='%F{blue}%~%f %# '
fi

zplug zdharma-continuum/fast-syntax-highlighting
