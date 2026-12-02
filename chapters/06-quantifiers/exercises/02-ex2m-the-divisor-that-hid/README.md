---
id: 06-02-ex2m
tier: core
minutes: 8
lesson: 06-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The divisor that hid

A teammate wanted to record: "if `a` is positive, then every divisor of `a` is positive." They wrote:

```text
theorem divisors_of_a (a : Nat) (h : 0 < a) : ∀ a : Nat, a ∣ a → 0 < a
```

`∣` is read "divides" and typed `\mid`. The `∀ a` binds a new `a` that has nothing to do with the parameter `a`, and the hypothesis `h` is about the parameter. Read on its own, the part after the colon says: every number that divides itself is positive. Every number divides itself, so it says that every natural number is positive, which fails at 0.

1. `inner_claim_false_at_zero`: the inner statement. Show that it is false. `intro hall` is supplied, so the goal is `False`.
2. `divisors_renamed`: the statement the teammate meant, with the divisor named `d` and no second `a`. Prove it; the library fact is `Nat.pos_of_dvd_of_pos` (lesson 04-02).

The file is `chapters/06-quantifiers/exercises/02-ex2m-the-divisor-that-hid/DivisorShadow.lean`. A code variant of the same skill is `06-02-ex2`; do either.

Done when: `./prove check 06-02-ex2m` prints "goal met: pass".
