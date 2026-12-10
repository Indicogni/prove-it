<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 44 twin paper item: why flattening is sound

This part is graded by you, against "44-gate-twin paper rubric" in
`chapters/44-writing-tactics/HINTS.md`. Write it after the file passes. Write your answers in your
own `NOTES.md` (`./prove notes 44`) or on paper, then open the rubric. Write in sentences, as you
would explain the tactic to a teammate who has not seen Lean.

Use these words for the normal form of a `ListTerm` `t`, whatever your own definitions call them:
its **pieces** `P(t)`, the list of its atoms and one-element lists from left to right, with every
`[]` dropped and every grouping forgotten. For a list of pieces `L`, write `J(L)` for the lists the
pieces stand for, joined in order. If your normal form is different, say how it maps onto these
words before you start.

## 1. Joining distributes over `++`

Prove that for any two lists of pieces `L` and `M`, `J(L ++ M) = J(L) ++ J(M)`. State the
induction you use, write the step case in full, and name the property of `++` on lists that the
step needs.

## 2. The soundness of flattening

Prove, by structural induction on `t`, that for every assignment of lists and elements to the
atoms, `denote t = J(P(t))`. Write all four cases. In the `app a b` case, name each induction
hypothesis where you use it and the point where part 1 is used.

Then finish the argument: if two terms have the same pieces, why do they stand for the same list
under every assignment? What exactly does the kernel compute when it checks your proof?

## 3. The other direction, and its limits

Explain in three to five sentences why `append_norm` succeeds on every pair of sides that are equal
after regrouping and dropping `[]`. Then give one true equation between lists of natural numbers
built from `++` and `[]` that `append_norm` does not prove, and say which design decision of the
requirement leaves it out. Compare with the gate: which of its two normalizing steps has no
counterpart here, and why would adding it be wrong for lists?
