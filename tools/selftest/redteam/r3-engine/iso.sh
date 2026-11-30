#!/bin/sh
# Make (once) an isolated engine copy at $1: the repo's lakefile.toml, links to its data folders,
# and copies of the prove and prove-worker binaries. Prints the path of the copied prove binary.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/../../../.." && pwd)
E=$1
if [ ! -x "$E/.lake/build/bin/prove-worker" ]; then
  mkdir -p "$E/.lake/build/bin"
  cp "$REPO/lakefile.toml" "$E/"
  for d in chapters site math tools; do ln -sfn "$REPO/$d" "$E/$d"; done
  cp -r "$REPO/generated" "$E/generated"
  cp -p "$REPO/.lake/build/bin/prove" "$REPO/.lake/build/bin/prove-worker" "$E/.lake/build/bin/"
fi
echo "$E/.lake/build/bin/prove"
