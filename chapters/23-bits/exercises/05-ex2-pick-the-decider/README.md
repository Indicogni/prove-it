---
id: 23-05-ex2
tier: core
minutes: 8
lesson: 23-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pick the decider

`PickDecider.lean` holds three claims. Each one is closed by a single tactic, and the grader accepts exactly one tactic per proof. The lesson's rule is to use the least trust that reaches the goal: try `decide` first, then `decide +kernel`, then a procedure for claims with variables.

1. `naive_ok_low_half`: for every pair of 4-bit offsets with `lo ≤ hi` and `hi < 8`, the naive midpoint equals the safe one. Below 8, the sum of two offsets fits in 4 bits, so nothing wraps.
2. `last_index_last_slot`: a ring buffer is a fixed array of slots that a program fills in a circle; with 1024 slots, `slot i` keeps the low ten bits of the index `i` (`CONCEPTS.md`, 23-03, says why that is the slot). The largest 64-bit index, written `2 ^ 64 - 1`, lands in slot 1023.
3. `sector_aligned`: an offset that is a multiple of 4096 (a page) is a multiple of 512 (a disk sector).

Before you type, sort them: which claim has a free variable, which is closed but written with a power, and which is a finite check over small words? If a tactic refuses, read its message before you try the next one. `bv_decide` and `grind` are refused here.

On `naive_ok_low_half` the grader refuses `decide +kernel`, although it would close the claim with the same footprint: plain `decide` reaches it, and the kernel option is kept for the sign that a limit was met.

File: `chapters/23-bits/exercises/05-ex2-pick-the-decider/PickDecider.lean`

Done when: `./prove check 23-05-ex2` prints "goal met: pass".
