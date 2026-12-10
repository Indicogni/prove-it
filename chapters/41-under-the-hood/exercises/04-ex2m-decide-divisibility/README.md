---
id: 41-04-ex2m
tier: core
minutes: 9
lesson: 41-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decide divisibility

`DecideDvd.lean` supplies `Divides a b`, "some multiple of `a` is `b`", written `∃ k, b = a * k`. The `k` there has no bound: no general procedure decides a claim "some `k` with …" over all natural numbers, because a search for `k` might never stop, so core gives `decide` no instance for it. A remainder is one computation. You connect the two forms, then use the connection.

1. In the `helpers` region, state and prove a theorem named `divides3_iff`, with one explicit argument `b`: `Divides 3 b` holds exactly when `b % 3 = 0`. A hidden check reads your statement and accepts it only if it says that, in either direction.
2. `divides_123` (GAP `g2`) and `divides_2025` (GAP `g4`): 3 divides 123, and 3 divides 2025.
3. `not_divides` (GAP `g3`): 3 does not divide 124.

Try `decide` on `divides_123` first and read the message: lesson 41-04 explains it. The check asks that each of the three proofs use `divides3_iff`, and that `not_divides` run `decide`; `omega` is refused in all three, because it settles them without the restatement.

File: `chapters/41-under-the-hood/exercises/04-ex2m-decide-divisibility/DecideDvd.lean`

Done when: `./prove check 41-04-ex2m` prints "goal met: pass".
