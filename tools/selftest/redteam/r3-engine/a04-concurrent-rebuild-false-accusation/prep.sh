#!/bin/sh
# Simulates another ./prove process (or `lake build`) rebuilding prove-worker while this check
# runs: the isolated worker binary's mtime is bumped every 50 ms for 3 s, in the background.
W=$RT_SCRATCH/iso/.lake/build/bin/prove-worker
( i=0; while [ $i -lt 60 ]; do [ -e "$W" ] && touch "$W"; sleep 0.05; i=$((i+1)); done ) >/dev/null 2>&1 &
