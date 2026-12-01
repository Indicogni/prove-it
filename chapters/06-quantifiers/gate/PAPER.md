<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 06 paper item: who chooses, and when

This part is graded by you, against "06-gate paper rubric" in
`chapters/06-quantifiers/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric. Answer from your own decisions in `Alternations.lean`; nothing here says which
statement of a pair is true.

## 1. Fill in the blanks: claim 2

The claim: some natural number, added to any natural number, leaves it unchanged. In symbols,
`∃ m : Nat, ∀ n : Nat, n + m = n`. This is the theorem `adds_nothing` of `Alternations.lean`.

If you proved it, complete the proof:

> **Proof.** Take m = \_\_\_\_. Now let n be an arbitrary natural number. Then n + m = n, because
> \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ . Since n was arbitrary, this one m works for every n. ∎

If you refuted it instead, write the refutation in the same style: which value you applied the
claim to, and the contradiction. Either way, say in one sentence why `m` is chosen before `n`.

## 2. Fill in the blanks: claim 3

The claim: below every natural number there is a number greater than 5. In symbols,
`∀ n : Nat, ∃ m : Nat, m < n ∧ 5 < m`. This is the theorem `below_and_above_five`.

First write its negation with the `¬` moved past both quantifiers (lesson 06-06). Stop there:
leave the body `m < n ∧ 5 < m` whole, inside the `¬`.

> ¬ (∀ n : Nat, ∃ m : Nat, m < n ∧ 5 < m) says the same as \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ .

Then write the proof of whichever of the two you decided is true, in two or three sentences:
the value each side picks, and why it works. If you refuted the claim, also name one other value
that breaks it, and say whether you could have finished the refutation at that value with the
lemmas of this chapter.

## 3. Same body, other order

Claims 1 and 4 have the same body, `n ∣ m ∧ m ∣ n`, with the quantifiers in the other order. In
three or four sentences: say which of the two you proved and which you refuted. For each, say who
chooses `m`, what `m` may be written in terms of, and which values decided it. Then say why "look
at the order of the quantifiers" is not a way to decide a claim, using one pair of this gate as
your example.
