---
id: 22-02-ex2
tier: core
minutes: 8
lesson: 22-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The shipping total

A checkout takes a coupon off the subtotal. If what is left is 5000 cents or more, shipping is free; otherwise it costs 499 cents. Then the shipping is added to the total. The checkout promises the customer two things at once: the coupon comes off in full, and shipping adds at most 499 cents. As one inequality: `total + coupon ≤ subtotal + 499`. The promise is made only for orders whose coupon is not larger than the subtotal.

1. Prove `checkout_bound`, the triple with that precondition and that postcondition. The proof is yours from the first line.
2. Finish `checkout_bound_witness`. Its first line, `apply checkout_bound.holds 10 order receipt`, is supplied: it uses the triple's own field on one real order, a 2000-cent subtotal with a 500-cent coupon, and the state `receipt` the program should leave. Prove each hypothesis that remains, one GAP per hypothesis: that `order` meets the precondition, and that the run of `checkout` on `order` within a budget of 10 ends in `receipt`. Both are closed statements about numbers and records. The witness is not about its conclusion, which `decide` could check alone: its point is that the theorem's hypotheses, the precondition and the run, hold for one real input, so the theorem is not true only because they never hold.

File: `chapters/22-hoare-triples/exercises/02-ex2-shipping-total/ShippingTotal.lean`

Done when: `./prove check 22-02-ex2` prints "goal met: pass".
