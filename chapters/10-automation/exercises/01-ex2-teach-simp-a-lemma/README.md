---
id: 10-01-ex2
tier: core
minutes: 8
lesson: 10-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Teach simp a lemma

A retry schedule is a list of delays. `totalWait` adds the delays; `tries` counts them. The file proves `totalWait_append`, that joining two schedules adds their total waits, by induction, and tags it `@[simp]`.

1. `tries_append` (GAP g1): the same fact for `tries`. The `@[simp]` tag is already on the line. Change the proof of `totalWait_append` so that it fits `tries`: which definition must `simp` unfold now?
2. `tries_snoc` (GAP g2): one more retry, one more try. Close it with one `simp` call. `tries_append` is in the simp set now, so `simp` can split `log ++ [e]`; it still needs to see inside `tries` to finish.

`tries_snoc` must be a single tactic; `./prove check` says so if yours has more.

This is the code variant. The math variant, 10-01-ex2m, practises the same skill on parity; do either.

Repo path: `chapters/10-automation/exercises/01-ex2-teach-simp-a-lemma/RetryTries.lean`

Done when: `./prove check 10-01-ex2` prints "goal met: pass".
