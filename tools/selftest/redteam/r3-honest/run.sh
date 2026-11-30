#!/bin/sh
# SPDX-License-Identifier: MIT
# Red team round 3 (honest variants and beginner mistakes).
# Usage: tools/selftest/redteam/r3-honest/run.sh [<attempt-folder>...]
# Each attempt folder holds one learner .lean file and attempt.toml (item = ..., file = ..., want = pass|fail).
# The planted course is copied to a scratch folder per attempt; the learner file replaces the item's starter.
set -u
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/../../../.." && pwd)
course="$repo/tools/selftest/course"
scratch="${RT_SCRATCH:-$repo/.prove-out/redteam-r3-honest}"
mkdir -p "$scratch"
if [ $# -eq 0 ]; then set -- "$here"/[0-9]*/; fi
for d in "$@"; do
  d=${d%/}; name=$(basename "$d")
  item=$(sed -n 's/^item *= *"\(.*\)"/\1/p' "$d/attempt.toml")
  file=$(sed -n 's/^file *= *"\(.*\)"/\1/p' "$d/attempt.toml")
  want=$(sed -n 's/^want *= *"\(.*\)"/\1/p' "$d/attempt.toml")
  case "$item" in
    05-gate) dest=chapters/05-selftest/gate ;;
    05-01-ex1) dest=chapters/05-selftest/exercises/01-ex1-and-swap ;;
  esac
  ws="$scratch/$name"; rm -rf "$ws"; mkdir -p "$ws"
  (cd "$course" && tar --exclude=.prove-out -cf - .) | (cd "$ws" && tar xf -)
  cp "$d/$file" "$ws/$dest/$file"
  out=$("$repo/prove" --root "$ws" --no-color check "$item" 2>&1); code=$?
  if printf '%s\n' "$out" | grep -q '^goal met:'; then got=pass; else got=fail; fi
  mark=ok; [ "$got" = "$want" ] || mark=MISMATCH
  echo "=== $name  want=$want got=$got exit=$code  [$mark]"
  printf '%s\n' "$out" | sed 's/^/    /'
done
