#!/bin/bash
# merge_queue.sh IID... (run inside the repo): lands merge requests one at a time, in order. For each: rebase onto main
# when behind, wait for its pipeline (starting one when it waited behind others without one: pushed with
# `git push -o ci.skip` and the pipeline its opening started cancelled), retry failed jobs once, then approve
# and merge at the tested
# head (no squash, branch removed) and cancel main's repeat pipeline when trees match. A merge
# request that still fails is skipped and reported. Prints one summary at the end.
# Run it from inside the repo (or set REPO); the GitLab project comes from that repo's origin.
REPO="${REPO:-$(git rev-parse --show-toplevel)}" || exit 1
ORIGIN=$(git -C "$REPO" remote get-url origin | sed -E 's#^(git@[^:]+:|https?://[^/]+/)##; s#\.git$##')
P="projects/$(python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1], safe=""))' "$ORIGIN")"
api() { for n in 1 2 3; do out=$(glab api "$@" 2>/dev/null) && [ -n "$out" ] && { echo "$out"; return 0; }; sleep 10; done; return 1; }
field() { python3 -c "import json,sys; m=json.load(sys.stdin); print($1)"; }
main_sha() { git -C $REPO ls-remote origin refs/heads/main | cut -f1; }
summary=""
for IID in "$@"; do
  result="failed"
  for round in 1 2 3; do
    MAIN=$(main_sha); BASE=$(api "$P/merge_requests/$IID" | field 'm["diff_refs"]["base_sha"]')
    if [ "$BASE" != "$MAIN" ]; then
      api -X PUT "$P/merge_requests/$IID/rebase" >/dev/null; sleep 40
      err=$(api "$P/merge_requests/$IID?include_rebase_in_progress=true" | field 'm.get("merge_error") or ""')
      [ -n "$err" ] && { result="rebase conflict"; break; }
    fi
    SHA=$(api "$P/merge_requests/$IID" | field 'm["sha"]'); retried=""; started=""; polls=0; sleep 30
    end=$((SECONDS+5400))
    while [ $SECONDS -lt $end ]; do
      read -r PID ST PSHA < <(api "$P/merge_requests/$IID" | field '(m.get("head_pipeline") or {}).get("id"), (m.get("head_pipeline") or {}).get("status"), (m.get("head_pipeline") or {}).get("sha")' | tr -d "(),'")
      polls=$((polls+1))
      # Pushed without a pipeline (and the one opening it started cancelled), and not rebased here, so
      # nothing has started one: run its one pipeline now. With no pipeline at all, wait one poll first,
      # as GitLab may still be creating one.
      if [ -z "$started" ] && { { [ "$ST" = "None" ] && [ "$polls" -ge 2 ]; } || { { [ "$ST" = "skipped" ] || [ "$ST" = "canceled" ]; } && [ "$PSHA" = "$SHA" ]; }; }; then
        api -X POST "$P/merge_requests/$IID/pipelines" >/dev/null; started=1; sleep 60; continue
      fi
      if [ "$ST" = "failed" ] && [ -z "$retried" ]; then
        for j in $(api "$P/pipelines/$PID/jobs?per_page=50" | python3 -c 'import json,sys; print(" ".join(str(j["id"]) for j in json.load(sys.stdin) if j["status"]=="failed"))'); do api -X POST "$P/jobs/$j/retry" >/dev/null; done
        retried=1; sleep 90; continue
      fi
      case "$ST" in success|failed|canceled) break;; esac
      sleep 90
    done
    if [ "$ST" != "success" ]; then
      result="pipeline $ST: $(api "$P/pipelines/$PID/jobs?per_page=50" | python3 -c 'import json,sys; print(",".join(j["name"] for j in json.load(sys.stdin) if j["status"]!="success"))')"; break
    fi
    [ "$(main_sha)" != "$MAIN" ] && continue
    api -X POST "$P/merge_requests/$IID/approve" -f sha=$SHA >/dev/null
    # The merge can succeed while its answer is lost, so the state decides, not the call.
    api -X PUT "$P/merge_requests/$IID/merge" -f sha=$SHA -F squash=false -F should_remove_source_branch=true >/dev/null
    if [ "$(api "$P/merge_requests/$IID" | field 'm["state"]')" = "merged" ]; then
      result="merged"
      git -C $REPO fetch -q --prune origin
      if [ "$(git -C $REPO rev-parse origin/main^{tree})" = "$(git -C $REPO rev-parse $SHA^{tree})" ]; then
        sleep 10; mp=$(api "$P/pipelines?ref=main&per_page=1" | python3 -c 'import json,sys; print(json.load(sys.stdin)[0]["id"])'); api -X POST "$P/pipelines/$mp/cancel" >/dev/null
      fi
      break
    fi
  done
  summary="$summary
!$IID: $result"
done
echo "QUEUE DONE:$summary"
echo "main: $(main_sha)"
