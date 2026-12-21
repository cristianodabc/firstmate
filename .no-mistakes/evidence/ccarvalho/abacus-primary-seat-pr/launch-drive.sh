#!/usr/bin/env bash
# Live: launcher with a RELATIVE FM_ABACUSAI_BIN -> real abacusai on a lab tmux socket.
W=$1
LAB=$(mktemp -d "${TMPDIR:-/tmp}/fm-lab.XXXXXX"); CALL=$(mktemp -d "${TMPDIR:-/tmp}/fm-call.XXXXXX")
PRI=$(mktemp -d "${TMPDIR:-/tmp}/fm-pri.XXXXXX"); command git -C "$W" archive HEAD | tar -x -C "$PRI"; command git init -q "$PRI"; command git -C "$PRI" add -A; command git -C "$PRI" -c user.name=t -c user.email=t@example.invalid commit -q -m i; "$PRI/bin/fm-lab-home.sh" create "$LAB" >/dev/null || { echo "lab create failed"; exit 1; }
mkdir -p "$LAB/tmux" "$CALL/rel"
REAL=$(command -v abacusai)
ln -s "$REAL" "$CALL/rel/abacusai"
export TMUX_TMPDIR="$LAB/tmux"
env -u NO_MISTAKES_GATE -u FM_GATE_REFUSE_BYPASS -u FM_ROOT_OVERRIDE -u FM_STATE_OVERRIDE -u FM_DATA_OVERRIDE -u FM_CONFIG_OVERRIDE -u FM_PROJECTS_OVERRIDE \
  tmux -L fm-lab new-session -d -x 200 -y 50 -s primary -c "$CALL" -e FM_HOME="$LAB" -e FM_ABACUSAI_BIN=rel/abacusai bash -c '"$0"; echo LAUNCHER_EXIT=$?; sleep 60' "$PRI/bin/fm-abacusai-primary.sh"
tmux -L fm-lab set-option -g remain-on-exit on; sleep 12
echo "--- pane (head)"; tmux -L fm-lab capture-pane -p -t primary | head -25
echo "--- state record"; cat "$LAB/state/.abacusai-primary" 2>&1
echo "--- state files"; /bin/ls -A "$LAB/state" | head
tmux -L fm-lab kill-server 2>/dev/null
rm -rf "$LAB" "$CALL" "$PRI"
