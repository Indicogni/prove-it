---
id: 30-03-ex2
tier: core
minutes: 8
lesson: 30-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# When the search says no

Two statements of the two-squares inequality, each written differently from Mathlib's `two_mul_le_add_sq`. On both, `exact?` reports that it could not close the goal (`math/chapters/30-meeting-mathlib/demos/SearchFailsAsWritten.lean` pins the failures). Both are true, and the lemma is the same. Your job is to restate each goal until the lemma fits it as written, then apply the lemma.

1. Put the cursor on each theorem and read the goal. Then read the lemma's card, `#check two_mul_le_add_sq`, and compare the two term by term: the order of the squares, the place of the 2, the grouping of the product.
2. For `two_mul_le_swapped`, find the one difference and remove it with one `rw` and a commutativity lemma. The cards for `add_comm`, `mul_comm`, `mul_assoc` and `mul_left_comm` are in `demos/NameCards.lean` and `demos/SearchLadderCards.lean` of this chapter.
3. For `inner_two`, the 2 sits inside the product. Plan the rewrites on paper first: which product does each lemma rewrite, and what is left? Write them in one `rw [...]` or in several.
4. When the goal shows `2 * a * b ≤ a ^ 2 + b ^ 2`, finish with `exact two_mul_le_add_sq a b`. You may run `exact?` at that point to confirm, then replace it.

Both theorems must use `rw`. The search tactics, `simp`, `omega`, `decide` and `grind` are refused in the check. A rewrite argument may name a term, as `mul_comm a b` does, but the checker does not accept `^` in a term you write inside a proof yet: `add_comm (b ^ 2) (a ^ 2)` is refused. Write `add_comm _ _`, or `add_comm` alone, and read which sum it rewrote.

The file is `math/chapters/30-meeting-mathlib/exercises/03-ex2-when-the-search-says-no/SearchSaysNo.lean`.

Done when: `./prove check 30-03-ex2` prints "goal met: pass".
