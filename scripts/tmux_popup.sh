#!/bin/bash
# Thanks to https://blog.meain.io/2020/tmux-flating-scratch-terminal/
width=${2:-100%}
height=${2:-75%}
if [[ "$(tmux display -p '#{session_name}')" == "float"* ]] \
   || [[ "$(tmux display -p '#{session_name}')" == "todo" ]]; then
    tmux detach-client
else
    SESSION_NAME=${FLOAT_SESSION_NAME:-}
    if [[ -z "$SESSION_NAME" ]]; then
        SESSION_NAME="float-$(tmux display -p '#{session_name}')-$(tmux display -p '#{active_window_index}')"
    fi

    tmux popup -d '#{pane_current_path}' -b simple -y 0 -w $width -h $height -E "tmux attach -t $SESSION_NAME || tmux new -s $SESSION_NAME"
fi
