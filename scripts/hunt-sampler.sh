#!/bin/bash
# Hunt for the loss of the macOS runner: samples the machine every second and
# writes the last samples to a commit comment every 10 s, which outlives the
# runner. Temporary; not for main.
set -u
api="https://api.github.com/repos/$GITHUB_REPOSITORY"
post() { # method url bodyfile
  curl -sS -m 8 -X "$1" -H "Authorization: Bearer $GITHUB_TOKEN" \
    -H "Accept: application/vnd.github+json" "$2" --data-binary "@$3"
}
tojson() { python3 -c 'import json,sys;print(json.dumps({"body":open(sys.argv[1],errors="replace").read()[-60000:]}))' "$1"; }
body=$(mktemp); json=$(mktemp); samples=$(mktemp)
echo "hunt $HUNT_NAME: started $(date -u +%T)" > "$body"
tojson "$body" > "$json"
id=$(post POST "$api/commits/$GITHUB_SHA/comments" "$json" | python3 -c 'import json,sys;print(json.load(sys.stdin)["id"])')
end=$(( $(date +%s) + 1500 ))
while [ "$(date +%s)" -lt "$end" ]; do
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    {
      printf '%s procs %s lsp %s stopped %s load %s | ' "$(date -u +%T)" "$(ps -A | wc -l | tr -d ' ')" \
        "$(pgrep fpp_lsp_server | wc -l | tr -d ' ')" "$(ps -A -o stat= | grep -c '^T')" "$(sysctl -n vm.loadavg)"
      vm_stat | awk '/Pages free/{f=$3} /Pages active/{a=$3} /Pages inactive/{i=$3} /wired/{w=$4} /stored in/{s=$5} /occupied/{o=$5} END{printf "free %d act %d inact %d wired %d stored %d occ %d (MiB) | ", f/64, a/64, i/64, w/64, s/64, o/64}'
      # The largest fpp processes: pid, resident MiB, state, what
      ps -A -o pid=,rss=,stat=,command= | grep '[f]pp' | sort -k2 -n -r | head -3 | awk '{printf "%s %dM %s %s; ", $1, $2/1024, $3, ($5=="--worker"?"worker":($5=="--stdio"?"server":"test"))}'
      echo
    } >> "$samples" 2>&1
    sleep 1
  done
  {
    echo "### hunt $HUNT_NAME ($HUNT_VARIANT), $(date -u +%T)"
    echo '```'
    echo "-- log"
    tail -n 45 "$HUNT_LOG" 2>/dev/null | cut -c1-160
    echo "-- events: count, then the largest"
    grep -c 'stop at' "$HUNT_LOG"; grep -c 'looked after' "$HUNT_LOG"; grep -c 'HUNT round' "$HUNT_LOG"
    grep -h 'stop at' "$HUNT_LOG" | sort -k7 -n | tail -n 6
    grep -h 'looked after' "$HUNT_LOG" | sort -k8 -n | tail -n 8
    grep -h 'test result: FAILED\|FAILED\|panicked' "$HUNT_LOG" | tail -n 5
    echo "-- samples with the least free memory"
    sort -t'|' -k2 "$samples" | awk '{for(i=1;i<=NF;i++) if($i=="free") print $(i+1), $0}' | sort -n | head -n 5 | cut -c1-330
    echo "-- samples"
    tail -n 40 "$samples" | cut -c1-330
    echo '```'
  } > "$body" 2>&1
  tojson "$body" > "$json"
  post PATCH "$api/comments/$id" "$json" > /dev/null
done
