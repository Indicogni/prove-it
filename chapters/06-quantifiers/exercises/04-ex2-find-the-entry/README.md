---
id: 06-04-ex2
tier: core
minutes: 8
lesson: 06-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Find the entry

A log is a list of response codes, and the supplied function `entryAt log i` reads the entry at position `i`, counting from 0, or gives `none` past the end. `codes` is the log `[200, 301, 404, 500]`.

1. `has_redirect`: some position of `codes` holds 301. Name it.
2. `has_server_error`: some position holds a code `c` with `c ≥ 500`. This statement has two `∃`s, so it needs two witnesses: the position and the code stored there.
3. `head_is_an_entry`: for any first entry `x` and any rest of the log, `x` sits at some position of `x :: rest`. You do not know the codes, so the witness cannot be found by looking: which position always holds the first entry?

`#eval entryAt codes 1` in a scratch line shows what a position holds; delete it before you check.

The file is `chapters/06-quantifiers/exercises/04-ex2-find-the-entry/FindTheEntry.lean`. The math variant of this item is `06-04-ex2m`; do either.

Done when: `./prove check 06-04-ex2` prints "goal met: pass".
