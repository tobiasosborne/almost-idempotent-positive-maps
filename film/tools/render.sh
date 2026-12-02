#!/usr/bin/env bash
# Render the film in pieces that fit a 10-minute call, then join them and lay the soundtrack in.
# Usage, from film/:  tools/render.sh [first-piece] [last-piece]   (pieces of 450 frames, 0-based)
# Then:                tools/render.sh mux
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p out/parts
TOTAL=$(node --input-type=module -e "const t=await import('./src/timeline.ts'); console.log(t.TOTAL)")
PIECE=450
NP=$(( (TOTAL + PIECE - 1) / PIECE ))
if [[ "${1:-}" == "mux" ]]; then
  ls out/parts/p*.mp4 | sort | sed "s|^out/parts/|file '|; s|$|'|" > out/parts/list.txt
  ffmpeg -y -loglevel error -f concat -safe 0 -i out/parts/list.txt -c copy out/silent.mp4
  ffmpeg -y -loglevel error -i out/silent.mp4 -i public/score.wav -map 0:v -map 1:a -c:v copy \
    -af "loudnorm=I=-16:TP=-2:LRA=11,alimiter=limit=0.70:attack=2:release=60:level=false" \
    -c:a aac -b:a 192k -ar 48000 -shortest -movflags +faststart out/twice-is-almost-once.mp4
  echo "out/twice-is-almost-once.mp4"
  exit 0
fi
A=${1:-0}; B=${2:-$((NP - 1))}
for ((i = A; i <= B; i++)); do
  s=$((i * PIECE)); e=$((s + PIECE - 1)); (( e >= TOTAL )) && e=$((TOTAL - 1))
  npx remotion render Silent "out/parts/p$(printf %02d $i).mp4" --frames=$s-$e --concurrency=4 --crf=16 --log=error
  echo "piece $i: frames $s-$e"
done
