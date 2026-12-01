---
id: 12-05-ex2
tier: core
minutes: 8
lesson: 12-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Replace the axiom

A shop takes 10 % off every price: `discount price` is `price - price / 10`, where `price / 10` rounds down, so the discount never comes out larger than 10 %. A teammate wanted the first theorem finished quickly and declared a basic principle with `axiom`:

```lean
axiom sub_le_self' : ∀ a b : Nat, a - b ≤ a
```

It is true: on `Nat`, taking something away never makes a number bigger. Lean accepts it without a proof.

1. Prove `discount_add` in GAP `g2`: the discounted price plus the discount is the price. Replace `discount` by its body first; then the arithmetic is linear.
2. Do what the teammate did. In GAP `g1`, write `exact sub_le_self' _ _` as the proof of `discount_le`. Run `./prove check 12-05-ex2`. Note whether Lean prints any error or warning about it, and read the line that names the axiom. Run `./prove axioms` on the file and read the line for `discount_le`.
3. Replace that proof with one that uses no declared axiom, in the shape of step 1. Run the check again.

The axiom stays in the file, outside the GAPs. A proof may sit next to an axiom; it fails only when it rests on one.

File: `chapters/12-honest-statements/exercises/05-ex2-replace-the-axiom/Discount.lean`

Done when: `./prove check 12-05-ex2` prints "goal met: pass".
