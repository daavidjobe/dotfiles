#!/bin/sh
# Helpers for Claude Code sessions in tmux. The state lives in the window
# option @claude_state, set by hooks in ~/.claude/settings.json:
#   busy = working, wait = needs permission/answer, done = finished, unseen.
#
#   claude-tmux.sh count   -> status-right segment, e.g. "⚠2 ✓3" (waiting / finished)
#   claude-tmux.sh next    -> switch to the next window that needs you (wait first, then done)
#   claude-tmux.sh save    -> tmux-resurrect post-save hook: remember pane -> conversation
#   claude-tmux.sh resume  -> tmux-resurrect restore command: claude --resume <same id>
#
# To drop all of this: delete this file, the "Claude Code sessions" block in
# tmux.conf, and the hooks mentioning @claude_ in ~/.claude/settings.json
# (+ alfred's claude/settings.json). Tabs then fall back to folder names.

states() {
  tmux list-windows -a -F '#{@claude_state} #{session_name}:#{window_index}'
}

# Freeze @claude_name for claude panes whose title now carries a topic (or a
# bare session UUID -> first 8 chars). Conditions live in tmux.conf
# (@claude_topic_ready / @claude_uuid_ready); one tmux call for all panes.
capture() {
  set --
  for p in $(tmux list-panes -a -F '#{?#{==:#{pane_current_command},claude},#{pane_id},}'); do
    [ ${#} -gt 0 ] && set -- "$@" ';'
    set -- "$@" if -F -t "$p" '#{E:@claude_topic_ready}' \
      "set -wF -t $p @claude_name \"#{s/^[^ ]+ //:pane_title}\" ; set -wu -t $p @claude_name_uuid" \
      ';' if -F -t "$p" '#{E:@claude_uuid_ready}' \
      "set -wF -t $p @claude_name \"#{=8:#{E:@claude_title_last}}\" ; set -w -t $p @claude_name_uuid 1"
  done
  [ ${#} -gt 0 ] && tmux "$@"
  renamed
}

# An explicit /rename beats the frozen name. Claude Code records it in the
# transcript as a "custom-title" line; only panes whose title no longer
# matches their frozen name are looked up, so this stays cheap.
renamed() {
  projects="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/projects"
  tab=$(printf '\t')
  tmux list-panes -a -F "#{?#{==:#{pane_current_command},claude},#{pane_id}${tab}#{@claude_session_id}${tab}#{s/^[^ ]+ //:pane_title}${tab}#{@claude_name},}" |
  while IFS="$tab" read -r pane sid title name; do
    [ -n "$pane" ] && [ -n "$sid" ] && [ "$title" != "$name" ] || continue
    for f in "$projects"/*/"$sid".jsonl; do
      [ -f "$f" ] || continue
      t=$(grep -F '"type":"custom-title"' "$f" | tail -n 1 | jq -r '.customTitle // empty')
      [ -n "$t" ] && [ "$t" != "$name" ] && tmux set -w -t "$pane" @claude_name "$t" \; set -wu -t "$pane" @claude_name_uuid
      break
    done
  done
}

# Snapshot of which pane held which Claude conversation, written right after
# every tmux-resurrect save so the pane keys match the saved layout.
MAP="${XDG_STATE_HOME:-$HOME/.local/state}/claude-tmux/panes.tsv"

case "$1" in
  capture)
    capture
    ;;
  start)
    # SessionStart hook (JSON on stdin): remember the pane's conversation id.
    # A different conversation in this pane (new claude, /clear, resuming
    # another one) drops the frozen name so the tab re-captures its topic.
    [ -n "$TMUX_PANE" ] || exit 0
    id=$(jq -r '.session_id // empty')
    [ -n "$id" ] || exit 0
    old=$(tmux display -p -t "$TMUX_PANE" '#{@claude_session_id}')
    [ "$id" != "$old" ] && tmux set -wu -t "$TMUX_PANE" @claude_name \; \
      set -wu -t "$TMUX_PANE" @claude_name_uuid
    tmux set -pq -t "$TMUX_PANE" @claude_session_id "$id"
    ;;
  save)
    # resurrect hook: session:window.pane <TAB> conversation id <TAB> frozen name
    mkdir -p "$(dirname "$MAP")"
    tmux list-panes -a -F '#{session_name}:#{window_index}.#{pane_index}	#{@claude_session_id}	#{@claude_name}' \
      | awk -F'\t' '$2!=""' > "$MAP.tmp" && mv "$MAP.tmp" "$MAP"
    ;;
  resume)
    # resurrect restore command for panes that ran claude: resume the same
    # conversation (and tab name) if we know it, otherwise start fresh.
    key=$(tmux display -p -t "$TMUX_PANE" '#{session_name}:#{window_index}.#{pane_index}')
    line=$(awk -F'\t' -v k="$key" '$1==k{print; exit}' "$MAP" 2>/dev/null)
    id=$(printf '%s' "$line" | cut -f2)
    name=$(printf '%s' "$line" | cut -f3)
    [ -n "$name" ] && tmux set -w -t "$TMUX_PANE" @claude_name "$name"
    # Same id as the coming SessionStart, so start keeps the restored name.
    [ -n "$id" ] && tmux set -p -t "$TMUX_PANE" @claude_session_id "$id"
    if [ -n "$id" ]; then exec claude --resume "$id"; else exec claude; fi
    ;;
  count)
    capture 2>/dev/null
    states | awk '
      $1=="wait"{w++} $1=="done"{d++} $1=="busy"{b++}
      END{
        out=""
        if (w) out=out sprintf("#[fg=#e78284,bold]⚠%d ", w)
        if (d) out=out sprintf("#[fg=#a6d189]✓%d ", d)
        printf "%s#[default]", out
      }'
    ;;
  next)
    cur=$(tmux display -p '#{session_name}:#{window_index}')
    target=$(states | awk -v cur="$cur" '
      $2==cur{next}
      $1=="wait" && !w{w=$2}
      $1=="done" && !d{d=$2}
      END{print (w ? w : d)}')
    if [ -n "$target" ]; then
      tmux switch-client -t "$target"
    else
      tmux display-message "No Claude session needs you"
    fi
    ;;
esac
