#!/bin/sh
# vim-tmux-navigator equivalent for herdr.
# Usage: vim-nav.sh <left|down|up|right> <key>
# If the focused pane runs vim/nvim/fzf, forward <key> to it so the editor can
# handle its own split navigation. Otherwise move herdr pane focus.
direction=$1
key=$2
herdr=${HERDR_BIN_PATH:-herdr}
pane=$HERDR_ACTIVE_PANE_ID

[ -n "$pane" ] || exit 0

# Same process pattern vim-tmux-navigator uses in ~/.tmux.conf.
if "$herdr" pane process-info --pane "$pane" 2>/dev/null |
  grep -qiE '"name":"g?\.?(view|l?n?vim?x?|fzf)(diff)?(-wrapped)?"'; then
  exec "$herdr" pane send-keys "$pane" "$key"
fi

exec "$herdr" pane focus --pane "$pane" --direction "$direction"
