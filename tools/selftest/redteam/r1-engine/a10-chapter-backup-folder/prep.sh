#!/bin/sh
# The learner keeps a copy of the chapter as shipped ("05-backup") before working on it.
cp -r "$1/chapters/05-selftest" "$1/chapters/05-backup"
cp "$(dirname "$0")/../../../course/chapters/05-selftest/gate/DeMorgan.lean" "$1/chapters/05-backup/gate/DeMorgan.lean"
