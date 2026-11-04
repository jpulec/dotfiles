#!/usr/bin/env fish

# Idle-gated recycler for the opencode systemd user service.
#
# `opencode serve` leaks MCP subprocesses and event listeners over long uptimes
# (the cgroup reached ~34G after a few days). We can't restart on a blind
# schedule because that could kill an in-progress session, so this only
# recycles when no session has been touched recently: if the most recently
# updated session is older than the idle threshold, nobody is working and it is
# safe to restart.

set --local idle_threshold_minutes 30

# Latest session activity in epoch ms, read straight from the local session db
# so this still works even if the server process itself is wedged. V2 sessions
# live in `session_v2`; the V1 `session` table is no longer updated.
set --local db (opencode debug paths db 2>/dev/null)
set --local last_ms (timeout 30 sqlite3 -readonly "$db" "SELECT COALESCE(MAX(time_updated), 0) FROM session_v2" 2>/dev/null)

if test -z "$last_ms"
    echo "opencode-recycle: could not read session activity; skipping to avoid interrupting work." >&2
    exit 0
end

set --local now_ms (date +%s%3N)
set --local idle_ms (math --scale=0 "$now_ms - $last_ms")
set --local threshold_ms (math --scale=0 "$idle_threshold_minutes * 60 * 1000")
set --local idle_min (math --scale=0 "$idle_ms / 60000")

if test $idle_ms -lt $threshold_ms
    echo "opencode-recycle: active $idle_min min ago (< $idle_threshold_minutes min); skipping." >&2
    exit 0
end

echo "opencode-recycle: idle $idle_min min; restarting opencode.service." >&2
systemctl --user restart opencode.service
