#!/bin/sh
# Emacs creates this dangling lock symlink next to a file while it has unsaved changes.
ln -s 'learner@laptop.12345:1700000000' "$1/$2/.#DeMorgan.lean"
