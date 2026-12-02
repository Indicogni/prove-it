---
id: 34-02-ex1
tier: warm-up
minutes: 5
lesson: 34-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Powers of two

Add the powers of 2 below `2 ^ n` and then add 1: `1 + 2 + 4 + … + 2 ^ (n - 1) + 1`. The claim is that you get `2 ^ n`. For `n = 3` that is `1 + 2 + 4 + 1`, which is 8.

`sum_pow_two_add_one` states it as `∑ i ∈ Finset.range n, 2 ^ i + 1 = 2 ^ n`. Read it carefully: the body of a `∑` stops before `+`, so the `+ 1` is added once, after the sum, not to every term (`demos/BigOperatorCards.lean` evaluates both readings). Prove it for every `n`; the lesson's Gauss sum, `examples/GaussSum.lean`, is the model.

What the checker requires: the proof uses `Finset.sum_range_succ`. The file imports only the module of finite sums, so Mathlib's closed form for a geometric sum is not there to stand in for the induction. `aesop`, `exact?`, `apply?` and `hint` are turned off. The checker does not yet accept `^` in lines you write: if you want a power rewritten, use `rw [pow_succ]`, never a `have` that states a power. Delete the `-- GAP` marker when you are done.

File: `math/chapters/34-combinatorics/exercises/02-ex1-powers-of-two/PowersOfTwo.lean`

Done when: `./prove check 34-02-ex1` prints "goal met: pass".
