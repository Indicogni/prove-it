---
id: 05-04-ex2m
tier: core
minutes: 8
lesson: 05-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The common divisors of a sum

A number `d` divides both `a` and `b` exactly when it divides both `a` and `a + b`. So the pairs `a, b` and `a, a + b` have the same common divisors, and the same greatest common divisor: this is the step behind Euclid's algorithm. Prove it.

The first line, `constructor <;> intro h`, is supplied. It splits the equivalence into its two directions and introduces the hypothesis `h` in both, so each bullet starts with a pair `h` in context and a pair to build. Use `h.1` and `h.2` for the halves of `h`, and `⟨_, _⟩` to build the new pair. Two library facts help: `Nat.dvd_add` (lesson 04-03) gives `d ∣ a + b` from `d ∣ a` and `d ∣ b`, and `Nat.dvd_add_right` (this lesson; its `#check` card is in REASON) is an iff, so take the direction you need with `.mp` or `.mpr`.

File: `chapters/05-connectives/exercises/04-ex2m-common-divisors-of-a-sum/CommonDivisorsShiftCore.lean`. Edit only the GAP regions. The statement has no hypotheses, so it needs no witness.

Done when: `./prove check 05-04-ex2m` prints "goal met: pass".
