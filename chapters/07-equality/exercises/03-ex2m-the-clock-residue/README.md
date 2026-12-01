---
id: 07-03-ex2m
tier: core
minutes: 8
lesson: 07-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The clock residue

A residue modulo `n` is a number `val` together with a proof, `lt`, that `val < n`: for `n ≥ 1`, an element of ℤ/nℤ written as its least non-negative representative. This course defines `Residue n` itself; Lean's library has its own version, `Fin n`. (`Residue 0` is empty: no `val` is below 0.) On a clock, `n = 12`. Each theorem gets the equation `h : n = 12` and a residue `r`. Prove both.

1. `residue_lt`: show that `r.val < 12`. The residue's own proof, `r.lt`, says `r.val < n`; turn the goal into that statement first.
2. `residue_last`: the residue is 11, the last hour. Show that `r.val + 1 = n`. One rewrite list on the goal, with both equations, closes it; the order matters.

A warning before you start: `rw [h] at r` looks like the direct move, and it leaves the old residue behind as `r✝`, which the goal still talks about (lesson 07-03, the dagger). Rewrite the goal, not the residue. In `residue_last`, a rewrite of `n` fails wherever the target still contains `r.val`, because `n` hides inside `r.val`: that rules out `rw [h] at hr`, and also `rw [h]` on the goal while `r.val` is still in it.

`residue_last` asks for `rw`.

The file is `chapters/07-equality/exercises/03-ex2m-the-clock-residue/ClockResidue.lean`.

Done when: `./prove check 07-03-ex2m` prints "goal met: pass".
