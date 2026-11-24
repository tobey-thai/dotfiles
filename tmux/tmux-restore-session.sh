#!/usr/bin/env bash
# Restore a saved layout into an existing, freshly created session.
# Usage: tmux-restore-session.sh <session> [basedir]
s="${1:?session name required}"
base="${2:-$HOME/.local/share/tmux}"
dir="$base/$s"
[ -s "$dir/state" ] || exit 0
placeholder="$(tmux list-windows -t "=$s" -F '#{window_id}' | head -n1)"
# move placeholder out of the way so saved indexes (incl. 0) are free
tmux move-window -d -s "$placeholder" -t "=$s:9999"
declare -A layouts; seen=" "; active=""
while IFS=$'\t' read -r w name layout p path act; do
  t="=$s:$w"
  if [[ "$seen" != *" $w "* ]]; then
    tmux new-window -d -t "$t" -n "$name" -c "$path" || { echo "restore: cannot create window $w" >&2; continue; }
    seen+="$w "
    layouts[$w]="$layout"
  else
    tmux split-window -d -t "$t" -c "$path"
  fi
  [ "$act" = 1 ] && active="$w"
done < "$dir/state"
for w in "${!layouts[@]}"; do tmux select-layout -t "=$s:$w" "${layouts[$w]}"; done
tmux kill-window -t "$placeholder" 2>/dev/null
[ -n "$active" ] && tmux select-window -t "=$s:$active"
exit 0
