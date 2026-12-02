---
id: 10-02-ex2m
tier: core
minutes: 12
lesson: 10-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Is 187 prime?

`PrimeOrNot.lean` defines `Prime` as in lesson 10-02: at least 2, and no `m` with `2 ≤ m < p` divides `p`. The worked theorem `not_prime_91` unfolds the definition and lets `decide` evaluate every check.

1. `not_prime_187`: the changed statement, 187 is not prime. Copy the proof of `not_prime_91` into the GAP first and read what Lean says. Then write a proof that does not ask Lean to evaluate every check: find a divisor of 187 yourself, on paper, and name it.
2. `prime_101`: 101 is prime. Here every check has to pass, so no single divisor can prove it. Ask a decider.
3. `cast_sub_of_le`: `((a - b : Nat) : Int)` subtracts in `Nat`, where `-` truncates at 0, and then casts the result to `Int` (`↑`, read "cast", as in the `omega` report of this lesson). The right side casts first and subtracts in `Int`, where nothing truncates. With `h : b ≤ a` the two agree. This is linear arithmetic with casts, `omega`'s territory.
4. `cast_sub_needs_le`: without `h` the claim is false. Find two numbers, on paper, where truncation changes the answer. Then `intro` the claim for all `a` and `b`, apply it to your two numbers with `have`, and let a tactic of this lesson see the contradiction.

Write every proof inside the GAPs; the statements are locked. Casts from `Nat` to `Int` are where Mathlib proofs most often stall; lesson 31-02 gives them their own tactics, and the habit starts here: before you push a cast through `-`, ask whether `b ≤ a`.

Repo path: `chapters/10-automation/exercises/02-ex2m-is-187-prime/PrimeOrNot.lean`

Done when: `./prove check 10-02-ex2m` prints "goal met: pass".
