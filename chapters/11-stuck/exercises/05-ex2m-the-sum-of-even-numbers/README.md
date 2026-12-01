---
id: 11-05-ex2m
tier: core
minutes: 8
lesson: 11-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The sum of even numbers

`sumEven n` is 2 + 4 + ⋯ + 2n, the sum of the first `n` even numbers. Its values are 0, 2, 6, 12, 20, …: each is a product of two consecutive numbers, `k * (k + 1)`. The claim `sumEven_pronic` says so with `∃ k` ("there is a `k`", typed `\exists`).

Before you write anything, try the claim in your head the way lesson 11-05 tried the sum of odd numbers. In the step from `m` to `m + 1`, the hypothesis only says that `sumEven m` is some `k * (k + 1)`. Take `m = 1` and pretend the sum so far were 0, which is `0 * 1`. Is 0 + 2 · 2 a product of two consecutive numbers? What does that tell you about the hypothesis?

So prove more first.

1. `sumEven_eq` (GAP g1): the sum is exactly `n * (n + 1)`. The induction and the `zero` case are supplied. In the `succ` case, open one step of `sumEven` and rewrite with `ih`. The goal then has products of sums; `omega` cannot multiply them out (lesson 10-02: a product of variables is an atom to it). Multiply them out with `simp only [Nat.add_mul, Nat.mul_add]`, then `omega` finishes.
2. `sumEven_pronic` (GAP g2): give the `k` and the proof in one anonymous constructor `⟨_, _⟩`. Which `k` works for every `n`?

The two distributive laws, with the types Lean reports for them (`demos/CheckCardsStrengthen.lean`):

```lean
/-- info: Nat.add_mul (n m k : Nat) : (n + m) * k = n * k + m * k -/
#guard_msgs in
#check Nat.add_mul
```

```lean
/-- info: Nat.mul_add (n m k : Nat) : n * (m + k) = n * m + n * k -/
#guard_msgs in
#check Nat.mul_add
```

The file is `chapters/11-stuck/exercises/05-ex2m-the-sum-of-even-numbers/SumOfEvens.lean`. A code variant of the same skill is `11-05-ex2`; do either.

Done when: `./prove check 11-05-ex2m` prints "goal met: pass".
