<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 44 paper item: why the normal form is sound

This part is graded by you, against "44-gate paper rubric" in
`chapters/44-writing-tactics/HINTS.md`. Write it after the file passes. Write your answers in your
own `NOTES.md` (`./prove notes 44`) or on paper, then open the rubric. Write in sentences, as you
would explain the tactic to a teammate who has not seen Lean.

Use these words for the normal form of a `SumTerm` `t`, whatever your own definitions call them:
its **numeral part** `N(t)`, the sum of its numerals, and its **atom list** `A(t)`, the index of
each atom it contains, once per occurrence, sorted in increasing order. For a list of indices `L`,
write `V(L)` for the sum of the values `ρ.getD i 0` of its indices `i`. If your normal form is
different, say how it maps onto these words before you start.

## 1. The merge lemma

Your atom list of `add a b` combines the two sorted lists `A(a)` and `A(b)` into one sorted list.
Prove that for any two lists `L` and `M` of indices, `V(merge L M) = V(L) + V(M)`, where `merge` is
the combining function you wrote. State the induction you use (on which list, and what the
induction hypothesis says), write the step case in full, and say which property of `+` each
equation uses. Then say whether your proof needed the two lists to be sorted, and why or why not.

## 2. The soundness of the normal form

Prove, by structural induction on `t`, that for every assignment `ρ`,
`denote ρ t = N(t) + V(A(t))`. Write all three cases. In the `add a b` case, name each induction
hypothesis where you use it and the point where part 1 is used.

Then finish the argument: if two terms `a` and `b` have the same numeral part and the same atom
list, why is `denote ρ a = denote ρ b` for every `ρ`? Why does this justify a proof that the
kernel checks with `Eq.refl true`, and what exactly does the kernel compute there?

## 3. The other direction, and its limits

Soundness says that `sum_norm` never proves a false equation. Explain in three to five sentences
why it also succeeds on every pair of sides that are equal after reordering the atoms and adding
the numerals: what does sorting do to two lists that hold the same indices the same number of
times? Then give one true equation between sums of natural numbers that `sum_norm` does not prove,
and say which design decision of the requirement leaves it out.
