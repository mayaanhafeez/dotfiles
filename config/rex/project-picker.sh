#!/usr/bin/env bash
# Adapter for rex-sessionizer: share the project list with tmux.
set -euo pipefail

current=
list_only=false
while [[ $# -gt 0 ]]; do
    case $1 in
        --work-dir) shift 2 ;; # The shared list already knows all three roots.
        --current) current=$2; shift 2 ;;
        --list) list_only=true; shift ;;
        *) echo "project-picker: unknown option: $1" >&2; exit 2 ;;
    esac
done

sessionizer="$HOME/.local/bin/tmux-sessionizer"
if $list_only; then
    exec "$sessionizer" --list
fi

# Fallback on clients that can't show the native picker.
header="Switch project"
[[ -n $current ]] && header="Current session: $current"
selected=$("$sessionizer" --list | fzf --header="$header" --prompt="project> ") || exit 0
[[ -n $selected ]] || exit 0
if ! rex "do" sessionizer_go path="$selected" >/dev/null; then
    read -r -p "Could not switch projects. Press Enter to close…"
fi
