---
id: rep-14
tier: rep
minutes: 10
lesson: 31-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-14: casts

This rep is in the math package: it needs Mathlib (`cd math && lake exe cache get`, once, lesson 30-01).

**The skill.** In `((new - old : ℕ) : ℤ)` the arrow `↑` (here written as a type ascription) is a function, `Nat.cast`, and facts do not cross it by themselves (lesson 31-02). `push_cast` moves casts inward through `+`, `*` and, given the hypothesis that makes it safe, `-`; `exact_mod_cast` and `norm_cast` remove casts that sit on both sides of a fact. Subtraction is where the trap is: on natural numbers `3 - 5` is `0`, on integers it is `-2`, so the cast of a difference equals the difference of the casts only when the first number is at least the second. On paper the cast is rarely written at all; the hypothesis `old ≤ new` is the sentence "the reading only goes up" that makes the subtraction safe.

**The task.** `MeterReadings.lean` has three theorems. Prove each with the cast tactics: `omega`, `linarith` and `grind` are switched off for this rep. In `used_as_int`, try `push_cast` without `[h]` once and read what is left.

File: `math/drills/reps/14-casts/MeterReadings.lean`

Done when: `./prove check rep-14` prints "goal met: pass".
