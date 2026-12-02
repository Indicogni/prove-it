---
id: 34-03-ex1
tier: warm-up
minutes: 5
lesson: 34-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Thirteen people

Thirteen people are numbered 0 to 12, and the months are numbered 1 to 12, as on a calendar. `month p` is the month person `p` was born in, and the hypothesis `hm` says every value of `month` is a real month: `1 ≤ month p ∧ month p ≤ 12`. Prove that two different people were born in the same month.

1. Decide what the pigeons are, what the holes are, and which map sends each pigeon to its hole. The pigeons and the map are already in the statement; Lean reads them off it. The holes are your choice, and this time they are not a `Finset.range`: the months start at 1. Mathlib writes the numbers from `a` to `b`, both included, as `Finset.Icc a b` (read "the closed interval from a to b").
2. Apply the pigeonhole lemma, `Finset.exists_ne_map_eq_of_card_lt_of_maps_to`, and give it your holes with a named argument, `(t := …)`.
3. Close the size goal. You need the size of your holes: guess the lemma's name the way lesson 34-03 reads names, and check your guess with `#check`. The first guess, `Finset.card_Icc` by analogy with `Finset.card_range`, is unknown to Lean: an interval lemma for one number type lives in that type's namespace, so look under `Nat.` (lesson 34-03 shows the card). Once the size is rewritten, the goal is arithmetic on numerals, and `norm_num` or `simp` closes it.
4. Close the maps-to goal: take a person and the fact that they are one of the thirteen (`intro`), turn the membership in the coerced set back into a `Finset` membership, then into the two inequalities of `hm`.

The theorem `two_share_month_witness` below yours applies it to a real month function, the person's number mod 12, plus 1; it is locked, and it passes once your proof does.

File: `math/chapters/34-combinatorics/exercises/03-ex1-thirteen-people/BirthMonths.lean`

Done when: `./prove check 34-03-ex1` prints "goal met: pass".
