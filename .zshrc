# Homebrew lives in /opt/homebrew on Apple Silicon, /usr/local on Intel Macs. Unset on Linux
if [[ $OSTYPE == darwin* ]]; then BREW=/opt/homebrew; [[ -d $BREW ]] || BREW=/usr/local; fi

# Sources the first file that exists. Plugins live in different places on Homebrew and Arch
source_first() { local f; for f; do [[ -r $f ]] && { . "$f"; return; }; done; }

PROMPT='%F{10}%n%f@%m %F{blue}%1~%f %F{10}~>%f '   # git branch lives in the tmux bar

# History in cache directory:
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.cache/zshhistory
setopt appendhistory
HISTORY_IGNORE='(*debugpy/launcher*)'   # don't save debugger launch commands
setopt HIST_IGNORE_ALL_DUPS             # keep only the latest copy of a repeated command
setopt HIST_IGNORE_SPACE                # a command starting with a space isn't saved
setopt NO_BEEP

# Emacs keybindings
bindkey -e

# Word motions (alt-backspace, alt-f/b) stop at punctuation
WORDCHARS='_.'

# y: open yazi, and stay in the folder you quit in
function y() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}

# Aliases
# eza as ls. Real ls is still there as \ls (scripts aren't affected, aliases are interactive only)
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

# New Ghostty window: attach to the last tmux session, or start one. Detach (prefix d) drops back to plain zsh
[[ $TERM_PROGRAM == ghostty && -z $TMUX ]] && { tmux attach 2>/dev/null || tmux new; }

export EDITOR='nvim'
export HUSHLOGIN=1

# Completion
[[ -n $BREW ]] && fpath=($BREW/share/zsh/site-functions $fpath)   # brew tools' completions (gh, docker, rg, fnm...)
zmodload zsh/complist
autoload -Uz compinit && compinit
zstyle ':completion:*' completer _complete                    # was _complete _ignored (2x the work)
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'  # exact, then case-insensitive (was 4 passes)
zstyle ':completion:*' menu no                                # fzf-tab draws the menu instead
zstyle ':completion:*' list-colors ''                         # coloured file lists
zstyle ':completion:*' group-name ''                          # group by type (branches, files, ...)
zstyle ':completion:*:descriptions' format '[%d]'             # group labels (fzf-tab ignores colours here)
zstyle ':completion:*:warnings' format '%F{yellow}-- no matches --%f'
zstyle ':completion:*:git-checkout:*' sort false             # keep git's order (recent branches first)

# fzf keys: Ctrl-R fuzzy history, Ctrl-T fuzzy file picker, Alt-C fuzzy cd
(( $+commands[fzf] )) && source <(fzf --zsh)

# fzf-tab: Tab opens fzf. Must load after compinit, before autosuggestions/highlighting
source_first ~/.local/share/zsh/fzf-tab/fzf-tab.plugin.zsh   # git clone https://github.com/Aloxaf/fzf-tab ~/.local/share/zsh/fzf-tab
zstyle ':fzf-tab:*' switch-group '<' '>'                     # < and > jump between groups (branches, files...)

# Grey ghost text from history as you type. Right arrow accepts, alt-f accepts one word
source_first $BREW/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
# Colours the command line as you type (red = command not found)
source_first $BREW/opt/zsh-fast-syntax-highlighting/share/zsh-fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh \
  /usr/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh

export PATH="$HOME/.local/share/fnm/aliases/default/bin:$PATH"

[ -f "$HOME/.ghcup/env" ] && . "$HOME/.ghcup/env" # ghcup-env

# Ctrl-G opens lazygit from the prompt. Same config path on macOS and Linux
export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml"
lazygit-widget() { lazygit </dev/tty; zle reset-prompt }
zle -N lazygit-widget
bindkey '^G' lazygit-widget

# Machine/work-specific settings live in ~/.zshrc.local, which is never committed
[ -f "$HOME/.zshrc.local" ] && . "$HOME/.zshrc.local"

# zoxide: cd learns your folders. `cd foh` jumps to the best match, `cdi` picks with fzf. Keep at end of file
(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd cd)"
