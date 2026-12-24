#!/bin/bash
# Watch the agent folders of one review round and exit when the main session must act.
# Run it as a background command: its exit wakes the main session.
# Usage: round_watchdog.sh <round dir> <agent tag>... [-- stale minutes, default 20]
#   e.g. round_watchdog.sh MD/CBRD-1/tmp/run/rounds r2a r2b r2c r2d r2e -- 20
# Each agent writes <round dir>/<tag>/DONE when it finishes.
# Exit 0: every agent wrote DONE.  Exit 1: some agent made no file change for <stale> minutes.
# Exit 2: disk or memory low. Reads only; never kills or deletes anything.

dir=$1; shift
tags=(); stale=20
while [ $# -gt 0 ]; do
  if [ "$1" = -- ]; then stale=$2; break; fi
  tags+=("$1"); shift
done

start=$(date +%s)
while true; do
  sleep 60
  done_n=0; slow=()
  for t in "${tags[@]}"; do
    d=$dir/$t
    if [ -f "$d/DONE" ]; then done_n=$((done_n + 1)); continue; fi
    if [ -d "$d" ]; then
      [ -z "$(find "$d" -mmin -"$stale" -print -quit 2>/dev/null)" ] && slow+=("$t")
    elif [ $(( $(date +%s) - start )) -gt $((stale * 60)) ]; then
      slow+=("$t(no dir)")
    fi
  done
  avail_gb=$(free -g | awk '/^Mem:/ {print $7}')
  disk_pct=$(df -P "$dir" | awk 'NR==2 {sub("%","",$5); print $5}')
  if [ "$avail_gb" -lt 25 ] || [ "$disk_pct" -gt 90 ]; then
    echo "LOW: mem available ${avail_gb}G, disk ${disk_pct}%"; exit 2
  fi
  if [ "$done_n" -eq "${#tags[@]}" ]; then echo "ALL DONE: ${tags[*]}"; exit 0; fi
  if [ ${#slow[@]} -gt 0 ]; then echo "STALE ${stale}m: ${slow[*]} (done $done_n/${#tags[@]})"; exit 1; fi
done
