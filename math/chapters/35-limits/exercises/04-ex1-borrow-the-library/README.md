---
id: 35-04-ex1
tier: warm-up
minutes: 5
lesson: 35-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Borrow the library

Lesson 35-01 proved `TendsTo recip 0` from the definition: a tolerance, a threshold above 1/ε, an index, then algebra. Mathlib proves the same fact about its own definition, and the bridge of this lesson connects the two. Here you borrow it.

The file is `math/chapters/35-limits/exercises/04-ex1-borrow-the-library/BorrowTheLibrary.lean`. It supplies the chapter's `TendsTo`, the reciprocal sequence `recip` and the bridge `tendsTo_iff_tendsto` with its proof.

1. Read the `#check` card of `tendsto_one_div_add_atTop_nhds_zero_nat` in the 35-04 section of `math/chapters/35-limits/demos/LimitCards.lean`. Which sequence, which filter, which limit?
2. Read the bridge's statement. Which side of the `↔` is your goal, and which side does Mathlib's fact give you?
3. Replace the `sorry` in `recip_tendsTo_zero'` with one term, written after `:=` with no `by`: it crosses the bridge in the right direction and hands over Mathlib's fact. A term is what `exact` would take; here it is the whole proof.

The proof must be a term that cites the bridge `tendsTo_iff_tendsto`; tactics are refused, and so are the Archimedean and rounding lemmas (`exists_nat_gt`, `Nat.ceil` and their relatives): the point is to borrow, not to choose a threshold again. No absolute value is needed.

Done when: `./prove check 35-04-ex1` prints "goal met: pass".
