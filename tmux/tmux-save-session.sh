#!/usr/bin/env bash
# Save layout of one tmux session. Usage: tmux-save-session.sh <session> [basedir]
# Keeps 2 rotating backups: state, state.1, state.2
s="${1:?session name required}"
base="${2:-$HOME/.local/share/tmux}"
dir="$base/$s"
tmux has-session -t "=$s" 2>/dev/null || exit 0
mkdir -p "$dir"
tmp="$dir/state.tmp"
tmux list-panes -s -t "=$s" -F '#{window_index}	#{window_name}	#{window_layout}	#{pane_index}	#{pane_current_path}	#{window_active}' > "$tmp"
[ -s "$tmp" ] || { rm -f "$tmp"; exit 0; }
cmp -s "$tmp" "$dir/state" && { rm -f "$tmp"; exit 0; }
[ -f "$dir/state.1" ] && mv -f "$dir/state.1" "$dir/state.2"
[ -f "$dir/state" ] && mv -f "$dir/state" "$dir/state.1"
mv -f "$tmp" "$dir/state"
