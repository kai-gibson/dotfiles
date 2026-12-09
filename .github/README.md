# Kai's Dotfiles for Arch Linux

## To Install:
Before installing, it's best to delete everything in .config, .local/bin,
and .local/share/fonts
```
echo ".dotfiles" >> .gitignore
git clone --bare https://github.com/kai-gibson/dotfiles.git $HOME/.dotfiles
alias config='/usr/bin/env git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
config checkout
```

## zsh plugins
Cloned with git so they're the same on every machine, whatever the package manager:
```
mkdir -p ~/.local/share/zsh && cd ~/.local/share/zsh
git clone https://github.com/Aloxaf/fzf-tab
git clone https://github.com/zsh-users/zsh-autosuggestions
git clone https://github.com/zdharma-continuum/fast-syntax-highlighting
```
Update with `git pull` in each folder.

## Machine-specific settings
Anything for one machine goes in `~/.zshrc.local`, which isn't committed. For example, notes:
```
export NOTES_DIR="$HOME/Notes"
export NOTES_SYNC=1
```
## Includes configs for:
- Fish shell
- Kitty terminal emulator
- Lf file manager
- Neovim (as an IDE)
- Rofi
- Tmux

## And Custom builds of:
- Dwm
- Dwm blocks

## Dependencies:
- System:
    - git
    - fish
    - kitty
    - rofi
    - lf
    - neovim
    - tmux
    - lxappearance
    - lightdm
    - neofetch
    - tlp
    - tlp ui
    - autocpufreq
- Dwm autostart:
    - feh
    - picom
    - lxsession
    - udiskie
    - cbatticon
    - nextcloud-client
    - nm-applet
    - brave
    - logseq
    - kitty
- Neovim and Lf:
    - nodejs
    - bat
    - fzf
    - ripgrep
    - fd
    - lazygit
    - trash-cli
    - dragon-drop
    - p7zip
    - bleachbit
    - ueberzug
