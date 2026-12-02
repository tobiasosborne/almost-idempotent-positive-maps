#!/usr/bin/env bash
# Codex usage against linear pace through the rate-limit window, read from the newest
# local Codex session log. Prints: used %, pace %, margin (used - pace, in points).
# Usage: scripts/codex-quota.sh [epoch-seconds]   (default: now; pass a time to see the pace then)
set -euo pipefail
now=${1:-$(date +%s)}
line=""
for f in $(find "$HOME/.codex/sessions" -name '*.jsonl' -mmin -240 -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -40 | cut -d' ' -f2); do
  line=$(grep -o '"primary":{"used_percent":[0-9.]*,"window_minutes":[0-9]*,"resets_at":[0-9]*' "$f" | tail -1 || true)
  [ -n "$line" ] && { src=$f; break; }
done
[ -z "$line" ] && { echo "no rate-limit record in the last 4 hours of Codex logs"; exit 1; }
used=$(sed -E 's/.*"used_percent":([0-9.]+).*/\1/' <<<"$line")
win=$(sed -E 's/.*"window_minutes":([0-9]+).*/\1/' <<<"$line")
reset=$(sed -E 's/.*"resets_at":([0-9]+).*/\1/' <<<"$line")
LC_ALL=C awk -v u="$used" -v w="$win" -v r="$reset" -v n="$now" -v m="$(stat -c %Y "$src")" 'BEGIN{
  start=r-w*60; pace=(n-start)/(w*60)*100;
  printf "used %.1f%%  pace %.1f%%  margin %+.1f points  (window resets %s; record age %d s)\n",
    u, pace, u-pace, strftime("%a %d %b %H:%M", r), systime()-m }'
