---
id: 44-03-ex2m
tier: core
minutes: 12
lesson: 44-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Close a divisibility

A number divides every multiple of itself, and core Lean has the lemma: `Nat.dvd_mul_right a c : a ∣ a * c` (`∣` is read "divides", typed `\mid`). The file supplies `dvd_close`, a tactic for goals `a ∣ a * c`. It is the skeleton of lesson 44-03, read only: it runs in the main goal's context, gets the goal, asks `dvdCandidate` for a proof, checks the candidate's type against the goal with `isDefEq`, and only then fills the goal. You write `dvdCandidate`: read a goal `a ∣ b` and build `Nat.dvd_mul_right a ?c`, with a new hole `?c` for the other factor. The skeleton's `isDefEq` comparison fills that hole, or fails, and then the tactic stops with a message that shows both types.

1. In GAP `s1`, the body of `dvdCandidate target`: on a divisibility `a ∣ b`, return the candidate; on any other goal, stop with `throwError` and a message that shows the goal.
2. In GAPs `g1` and `g2`, prove the two theorems with `dvd_close`.

The gcd tactic of lesson 44-03 (`chapters/44-writing-tactics/examples/GcdDvdTactic.lean`) reads the same shape of goal.

The course's hidden checks use `dvd_close` on goals of this shape that you have not seen, with sums, products and numerals, and on `a ∣ c * a`, which is true but not of this shape: there the tactic must stop on its own line. Your `dvdCandidate` runs while Lean checks this file.

About 12 minutes.

File: `chapters/44-writing-tactics/exercises/03-ex2m-close-a-divisibility/DvdTactic.lean`

Done when: `./prove check 44-03-ex2m` prints "goal met: pass".
