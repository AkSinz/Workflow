#!/bin/bash
# run_locked.sh NAME LIMIT_SECONDS COMMAND...: runs COMMAND while holding the machine lock NAME, so only one heavy
# run of that kind (design checks, or a test or build run) goes at a time across every session on this Mac.
# The lock is the folder $LOCKS/NAME, taken only when mkdir succeeds; holder.txt in it names the holder (LABEL, the
# script's process id, a token and the start time). It waits until it holds the lock, takes over only a lock whose
# holder process is gone, runs COMMAND under LIMIT_SECONDS so a stall ends as a failure, and removes the folder only
# while it is still the holder. It never writes into a lock someone else holds.
# Waiters are served first come, first served: each takes a ticket in $LOCKS/NAME.queue (named by the time it arrived
# and its process id) and tries for the lock only while its ticket is the oldest one whose process is still running, so a
# long wait can't be lost again and again to newer runs. Tickets of waiters that have gone are cleared as they're met.
# Exit status: COMMAND's; 142 when the time limit stopped it.
# LOCKS defaults to ~/.cache/run_locked, one folder for every session on this Mac whichever account runs it; LABEL (who holds it, shown to waiters) defaults to the
# current folder's name. Example: LABEL=reports-check run_locked.sh test 3600 bun run test:jest:ci
set -u
NAME="${1:?lock name (design or test)}"; LIMIT="${2:?time limit in seconds}"; shift 2
[ $# -gt 0 ] || { echo "run_locked.sh: no command given" >&2; exit 2; }
case "$NAME" in design|test) ;; *) echo "run_locked.sh: the lock is design or test, not $NAME" >&2; exit 2;; esac
case "$LIMIT" in ''|*[!0-9]*) echo "run_locked.sh: the time limit is whole seconds" >&2; exit 2;; esac
LOCKS="${LOCKS:-$HOME/.cache/run_locked}"
LABEL="${LABEL:-$(basename "$PWD")}"
DIR="$LOCKS/$NAME"
TOKEN="$$-$(date +%s)-$RANDOM"
mkdir -p "$LOCKS"

holder_pid() { sed -n 's/^pid=//p' "$DIR/holder.txt" 2>/dev/null | head -1; }
holding() { grep -qx "token=$TOKEN" "$DIR/holder.txt" 2>/dev/null; }
release() { holding && rm -rf "$DIR"; }

QUEUE="$LOCKS/$NAME.queue"
mkdir -p "$QUEUE"
TICKET="$QUEUE/$(perl -MTime::HiRes=time -e 'printf "%.6f", time')-$$"
: >"$TICKET"
trap 'rm -f "$TICKET"' EXIT

# The oldest ticket whose waiter is still running; tickets of waiters that have gone are removed on the way.
first_ticket() {
  local t pid
  for t in $(ls "$QUEUE" 2>/dev/null | sort); do
    pid="${t##*-}"
    if kill -0 "$pid" 2>/dev/null; then echo "$t"; return; fi
    rm -f "$QUEUE/$t"
  done
}

waited=""
while :; do
  if [ "$(first_ticket)" = "${TICKET##*/}" ] && mkdir "$DIR" 2>/dev/null; then
    printf 'pid=%s\ntoken=%s\nlabel=%s\nsince=%s\n' "$$" "$TOKEN" "$LABEL" "$(date '+%Y-%m-%d %H:%M:%S %Z')" >"$DIR/holder.txt"
    rm -f "$TICKET"
    break
  fi
  pid=$(holder_pid)
  # A holder whose process is gone, or a folder left with no holder note for two minutes, is stale: move it aside in
  # one step (only one waiter's move succeeds) and try again.
  if [ -d "$DIR" ] && { { [ -n "$pid" ] && ! kill -0 "$pid" 2>/dev/null; } ||
    { [ -z "$pid" ] && [ -n "$(find "$DIR" -maxdepth 0 -mmin +2 2>/dev/null)" ]; }; }; then
    mv "$DIR" "$DIR.stale.$$" 2>/dev/null && rm -rf "$DIR.stale.$$" && continue
  fi
  if [ -z "$waited" ]; then
    echo "run_locked.sh: waiting for the $NAME lock, held by $(sed -n 's/^label=//p' "$DIR/holder.txt" 2>/dev/null || echo unknown)" >&2
    waited=1
  fi
  sleep 5
done
trap release EXIT

# COMMAND runs at low priority (nice 15), so the Mac stays responsive for its person while a heavy run goes on, and
# in a process group of its own, so the time limit, or a stop sent to this script, ends everything it
# started (a test runner's browsers and servers included), not only its first process.
# It waits by polling rather than in a blocking waitpid: macOS restarts a blocking waitpid after a signal and Perl only
# runs its handlers between operations, so an alarm or a stop sent during a blocking wait would never act.
perl -MPOSIX=WNOHANG -e '
  my $limit = shift;
  my $pid = fork() // die "run_locked.sh: fork: $!\n";
  if ($pid == 0) { setpgrp(0, 0); setpriority(0, 0, 15); exec @ARGV or die "run_locked.sh: exec: $!\n"; }
  setpgrp($pid, $pid);
  sub stop { my $code = shift; kill "TERM", -$pid; sleep 5; kill "KILL", -$pid; exit $code; }
  $SIG{TERM} = sub { stop(143) };
  $SIG{INT} = sub { stop(130) };
  $SIG{HUP} = sub { stop(129) };
  my $deadline = time + $limit;
  until (waitpid($pid, WNOHANG) == $pid) {
    stop(142) if time >= $deadline;
    select(undef, undef, undef, 1);
  }
  my $st = $?;
  exit($st & 127 ? 128 + ($st & 127) : $st >> 8);
' "$LIMIT" "$@" <&0 &
runner=$!
# A stop sent to this script is passed to the runner, which ends the whole group before the lock is released.
trap 'kill -TERM "$runner" 2>/dev/null; wait "$runner"; release; exit 143' TERM
trap 'kill -INT "$runner" 2>/dev/null; wait "$runner"; release; exit 130' INT
trap 'kill -HUP "$runner" 2>/dev/null; wait "$runner"; release; exit 129' HUP
wait "$runner"
status=$?
[ "$status" -eq 142 ] && echo "run_locked.sh: stopped at the ${LIMIT}s limit: $*" >&2
exit "$status"
