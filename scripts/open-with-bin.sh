#!/usr/bin/env zsh
# Pick any program on $PATH with fzf (same list as zsh Alt+i) and open the given files with it.
#   Enter  -> run in this terminal (for TUI apps: nvim, less, ...)
#   Ctrl+o -> launch detached       (for GUI apps: gimp, mpv, ...)

(( $# )) || { echo "no files given"; exit 1; }

out=$(whence -pm '*' | sed 's:.*/::' | sort -u |
	fzf --expect=ctrl-o --prompt='open with> ' \
		--header="Enter: run here   Ctrl+o: launch detached   (${#@} file(s))") || exit 0

key=${out%%$'\n'*}
cmd=${out#*$'\n'}
[[ -n $cmd && $cmd != "$key" ]] || exit 0

if [[ $key == ctrl-o ]]; then
	setsid -f "$cmd" "$@" >/dev/null 2>&1
else
	"$cmd" "$@"
fi
