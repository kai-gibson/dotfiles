# Machine-specific settings, not committed
[ -f "$HOME/.zshrc.local" ] && . "$HOME/.zshrc.local"

# Homebrew: /opt/homebrew on Apple Silicon, /usr/local on Intel
if [[ $OSTYPE == darwin* ]]; then BREW=/opt/homebrew; [[ -d $BREW ]] || BREW=/usr/local; fi
# MacPorts. Set here as well as .zprofile, which the dotfiles overwrite
[[ -d /opt/local/bin ]] && export PATH="/opt/local/bin:/opt/local/sbin:$PATH"

# Plugins: a git clone in ~/.local/share/zsh, else Homebrew or Arch
source_first() { local f; for f; do [[ -r $f ]] && { . "$f"; return; }; done; }

PROMPT='%F{10}%n%f@%m %F{blue}%1~%f %F{10}~>%f '   # branch is in the tmux bar

# History in cache directory:
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.cache/zshhistory
setopt appendhistory
HISTORY_IGNORE='(*debugpy/launcher*)'
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt NO_BEEP

# Emacs keybindings
bindkey -e

# Alt-backspace stops at punctuation
WORDCHARS='_.'

# yazi, cd to where you quit
function y() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}

# Aliases
# Real ls is \ls
if (( $+commands[eza] )); then
  alias ls='eza --icons=always --group-directories-first'
  alias ll='eza -l --git --group-directories-first --icons=always'
  alias la='eza -la --git --group-directories-first --icons=always'
  alias lt='eza -T --git-ignore --icons=always'
fi
alias grep="grep --color=auto"
alias diff="diff --color=auto"
alias vim="nvim"
alias rmm="/usr/bin/env rm"
alias rm="trash"
alias weather="curl wttr.in"
alias config='/usr/bin/env git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
alias lazyconfig="lazygit --git-dir=$HOME/.dotfiles --work-tree=$HOME"
alias calc="noglob calc"
alias cpp='cd ~/Documents/cpp/small_projects/'

# Path
export PATH=$PATH:~/.local/bin
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Ghostty opens into tmux
[[ $TERM_PROGRAM == ghostty && -z $TMUX ]] && { tmux attach 2>/dev/null || tmux new; }

export EDITOR='nvim'
export HUSHLOGIN=1

# Completion
[[ -n $BREW ]] && fpath=($BREW/share/zsh/site-functions $fpath)   # brew completions
[[ -d /opt/local/share/zsh/site-functions ]] && fpath=(/opt/local/share/zsh/site-functions $fpath)
zmodload zsh/complist
autoload -Uz compinit && compinit
zstyle ':completion:*' completer _complete
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' menu no
zstyle ':completion:*' list-colors ''
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:warnings' format '%F{yellow}-- no matches --%f'
zstyle ':completion:*:git-checkout:*' sort false             # recent branches first

# fzf keys: Ctrl-R history, Ctrl-T files, Alt-C cd
(( $+commands[fzf] )) && source <(fzf --zsh)
# fd skips gitignored files, bat and eza preview
if (( $+commands[fd] )); then
  export FZF_CTRL_T_COMMAND='fd --type f --hidden --exclude .git'
  export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
fi
(( $+commands[bat] )) && export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
(( $+commands[eza] )) && export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons=always {}'"

# fzf-tab: after compinit, before the plugins below
source_first ~/.local/share/zsh/fzf-tab/fzf-tab.plugin.zsh   # git clone https://github.com/Aloxaf/fzf-tab
zstyle ':fzf-tab:*' switch-group '<' '>'

# Suggestions from history
source_first ~/.local/share/zsh/zsh-autosuggestions/zsh-autosuggestions.zsh \
  $BREW/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
# Syntax highlighting
source_first ~/.local/share/zsh/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh \
  $BREW/opt/zsh-fast-syntax-highlighting/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh \
  /usr/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh

export PATH="$HOME/.local/share/fnm/aliases/default/bin:$PATH"

[ -f "$HOME/.ghcup/env" ] && . "$HOME/.ghcup/env" # ghcup-env

# Ctrl-G: lazygit
export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml"
lazygit-widget() { lazygit </dev/tty; zle reset-prompt }
zle -N lazygit-widget
bindkey '^G' lazygit-widget


# zoxide as cd. Keep last
(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd cd)"
