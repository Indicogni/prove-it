---
id: 06-02-ex2m
tier: core
minutes: 8
lesson: 06-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The divisor that hid

A teammate wanted to record: "if 3 divides `a`, then 3 divides every multiple of `a`." They wrote:

```text
theorem multiples (a b : Nat) (h : 3 ∣ a) : ∀ a : Nat, a ∣ b → 3 ∣ b
```

`∣` is read "divides" and typed `\mid`. The `∀ a` binds a new `a` that has nothing to do with the parameter `a`, and the hypothesis `h` is about the parameter. Read on its own, the part after the colon says: every number that divides `b` makes 3 divide `b`. That fails as soon as 3 does not divide `b`, because 1 divides every number.

1. `inner_claim_false_at_one`: the inner statement at `b = 1`. Show that it is false. `intro hall` is supplied, so the goal is `False`.
2. `multiples_renamed`: the statement the teammate meant, with the multiple named `b` and no second `a`. Prove it.

The file is `chapters/06-quantifiers/exercises/02-ex2m-the-divisor-that-hid/DivisorShadow.lean`. A code variant of the same skill is `06-02-ex2`; do either.

Done when: `./prove check 06-02-ex2m` prints "goal met: pass".
