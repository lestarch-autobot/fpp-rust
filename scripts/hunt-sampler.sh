#!/bin/bash
# Hunt for the 47-minute loss of the macOS runner: every 10 s, writes the
# state of the machine to a commit comment, which outlives the runner.
set -u
api="https://api.github.com/repos/$GITHUB_REPOSITORY"
post() { # method url bodyfile
  curl -sS -m 20 -X "$1" -H "Authorization: Bearer $GITHUB_TOKEN" \
    -H "Accept: application/vnd.github+json" "$2" --data-binary "@$3"
}
body=$(mktemp); json=$(mktemp); history=$(mktemp)
echo "hunt $HUNT_NAME: started $(date -u +%T)" > "$body"
python3 -c 'import json,sys;print(json.dumps({"body":open(sys.argv[1]).read()}))' "$body" > "$json"
id=$(post POST "$api/commits/$GITHUB_SHA/comments" "$json" | python3 -c 'import json,sys;print(json.load(sys.stdin)["id"])')
while true; do
  {
    echo "### hunt $HUNT_NAME, sample $(date -u +%T)"
    echo '```'
    echo "processes: $(ps -A | wc -l)  fpp_lsp_server: $(pgrep fpp_lsp_server | wc -l)  stopped: $(ps -A -o stat= | grep -c '^T')"
    vm_stat | awk '/free|active|wired|compressor|Swap|stored in/ {printf "%s %s; ", $0, ""} END {print ""}' | tr -s ' '
    sysctl -n vm.swapusage 2>/dev/null
    uptime
    echo "-- top by memory"
    top -l 1 -o mem -n 8 -stats pid,ppid,command,mem,cmprs,state,time 2>/dev/null | tail -9
    echo "-- fpp_lsp_server (oldest first)"
    ps -A -o pid=,ppid=,stat=,etime=,rss=,command= | grep '[f]pp_lsp_server' | sort -k4 -r | head -12 | cut -c1-150
    echo "-- log"
    tail -n 12 "$HUNT_LOG" 2>/dev/null | cut -c1-200
    echo '```'
  } > "$body" 2>&1
  # The last sample and one line of each earlier one
  { cat "$body"; echo; echo '```'; tail -n 60 "$history"; echo '```'; } > "$body.all"
  sed -n 3,4p "$body" | tr '\n' ' ' | sed "s/^/$(date -u +%T) /" >> "$history"; echo >> "$history"
  python3 -c 'import json,sys;print(json.dumps({"body":open(sys.argv[1]).read()[:60000]}))' "$body.all" > "$json"
  post PATCH "$api/comments/$id" "$json" > /dev/null
  sleep 10
done
