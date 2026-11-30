#!/bin/sh
# The learner keeps a shortcut to the chapter folder inside it (`ln -s . here`), as some editors and
# file managers do for "recent" folders.
ln -s . "$1/chapters/05-selftest/here"
