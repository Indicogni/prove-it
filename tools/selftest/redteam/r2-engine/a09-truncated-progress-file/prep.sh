#!/bin/sh
# The previous run was interrupted (Ctrl-C, laptop sleep, disk full) while it wrote progress.json,
# leaving an empty file.
mkdir -p "$1/.prove-out"; : > "$1/.prove-out/progress.json"
