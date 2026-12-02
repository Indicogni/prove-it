---
id: 21-05-ex3
tier: stretch
minutes: 15
lesson: 21-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two pools agree

The edge service's database pool, written twice: inside the type (`Pool cap`, `Pool.acquire`, `Pool.release`) and beside it (`acquire`, `release` on plain counts). Two versions of one component should behave the same, and here you prove it. Chapter 25 calls this refinement; this is a small first case.

1. `acquire_agrees`: acquiring inside the type and reading the count gives what `acquire` gives on the count. `Option.map f` applies `f` under a `some` and leaves `none` alone; you do not need to write it. Open both definitions, then handle each outcome of the check.
2. `release_agrees`: releasing inside the type gives the count `release` gives.
3. `acquire_fits_of_pool`: for a count that comes from a pool, whatever `acquire` hands back fits. Prove it from `acquire_agrees` and the proof every pool carries: rewrite `h` backwards with `acquire_agrees`, let `simp` turn it into "some pool `q` came out of `p.acquire`", then use `q.fits`.

A witness, supplied, applies the third theorem to a real pool.

File: `chapters/21-invariants-in-types/exercises/05-ex3-two-pools-agree/PoolsAgree.lean`

Done when: `./prove check 21-05-ex3` prints "goal met: pass".
