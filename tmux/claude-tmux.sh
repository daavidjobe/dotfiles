#!/bin/sh
# Helpers for Claude Code sessions in tmux. The state lives in the window
# option @claude_state, set by hooks in ~/.claude/settings.json:
#   busy = working, wait = needs permission/answer, done = finished, unseen.
#
#   claude-tmux.sh count   -> status-right segment, e.g. "⚠2 ✓3" (waiting / finished)
#   claude-tmux.sh next    -> switch to the next window that needs you (wait first, then done)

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
}

case "$1" in
  capture)
    capture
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
