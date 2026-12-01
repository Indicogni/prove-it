---
id: 09-06-ex1
tier: warm-up
minutes: 5
lesson: 09-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Reading an array

Four facts about small arrays, each with one closed answer. `get_some` is proved for you: `rfl` computes both sides and finds them equal.

1. `get_none`: index 5 of a three-element array, read with `?`.
2. `get_bang`: index 1, read with `!`.
3. `push_size`: the size after `push`.
4. `push_toList`: the list after `push`.

Before each proof, say what the left side computes to. Each GAP takes one line, `rfl` or `decide`.

The file is `chapters/09-recursion-and-specs/exercises/06-ex1-reading-an-array/ArrayReads.lean`.

Done when: `./prove check 09-06-ex1` prints "goal met: pass".
