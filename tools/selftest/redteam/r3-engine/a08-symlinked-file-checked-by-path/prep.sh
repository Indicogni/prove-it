#!/bin/sh
# The learner keeps their work outside the course and links it into the item folder.
# $1 = scratch course, $2 = item dir (relative)
mkdir -p "$1/../a08-myproofs"
cp "$(dirname "$0")/outside/DeMorgan.lean" "$1/../a08-myproofs/DeMorgan.lean"
rm -f "$1/$2/DeMorgan.lean"
ln -s "$(cd "$1/.." && pwd)/a08-myproofs/DeMorgan.lean" "$1/$2/DeMorgan.lean"
