#!/usr/bin/env bash
# Master the soundtrack to about -16 LUFS integrated with true peak below -2 dBTP, keeping its rests:
# a gentle compressor on the strikes, then a measured (two-pass, linear) loudness gain, then a limiter.
# Usage, from film/: tools/master.sh public/score.wav out/master.wav
set -euo pipefail
IN=$1; OUT=$2
PRE="acompressor=threshold=-26dB:ratio=3:attack=3:release=150:knee=6:makeup=1"
M=$(ffmpeg -hide_banner -nostats -i "$IN" -af "$PRE,loudnorm=I=-16:TP=-2.5:LRA=20:print_format=json" -f null - 2>&1 | sed -n '/^{/,/^}/p')
g() { echo "$M" | python3 -c "import json,sys; print(json.load(sys.stdin)['$1'])"; }
GAIN=$(python3 -c "print(-16 - float('$(g input_i)'))")
ffmpeg -y -loglevel error -i "$IN" -af "$PRE,volume=${GAIN}dB,alimiter=limit=0.70:attack=1:release=80:level=false" -ar 48000 "$OUT"
echo "master: input $(g input_i) LUFS, gain ${GAIN} dB -> $OUT"
