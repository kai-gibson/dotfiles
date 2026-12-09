#!/bin/sh
# Prints " <branch>  " for the folder given, or nothing outside a git repo. Used by the tmux status bar.
b=$(git -C "$1" branch --show-current 2>/dev/null) && [ -n "$b" ] && printf ' %s  ' "$b"
