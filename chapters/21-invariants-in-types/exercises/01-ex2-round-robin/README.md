---
id: 21-01-ex2
tier: core
minutes: 8
lesson: 21-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Round robin

The edge service sends request number `n` to backend number `n % backends.size`, so requests go round the pool in turn. `pick` is supplied: it checks that the pool is not empty, names the check `h`, and passes `Nat.mod_lt n h` as the proof the read needs. Prove three facts about it.

1. `pick_empty`: an empty pool never answers.
2. `pick_some`: a pool with at least one backend always answers something. Unfold `pick` first and remove the `if` with what you know.
3. `pick_second_round`: when `n` is below the pool's size, request `n + backends.size` goes to the same backend as request `n` in the first round, `backends[n]`. One fact about `%` on `Nat` is yours to find: a number below the divisor is its own remainder. Find its name with `exact?` (lesson 11-03) on a standalone goal of your own, such as `have : n % backends.size = n := by exact?`. Inside the read, `rw` and the suggestions of `rw?` fail with "motive is not type correct" (lesson 21-01, "Rewriting inside a read").

A witness, supplied, applies `pick_second_round` to a pool of two backends.

File: `chapters/21-invariants-in-types/exercises/01-ex2-round-robin/RoundRobinCore.lean`

Done when: `./prove check 21-01-ex2` prints "goal met: pass".
