<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 41-review · Answer

**The flaw: the proof leaves the library's contract.** The theorem is true and the proof builds, but `./prove check 41-review` reports `Classical.choice`, and `./prove axioms` lists it for `bucket_eq_or_ne` beside `propext` and `Quot.sound`. The library allows only the last two.

The axiom comes from the first line, `by_cases h : x = y`. `by_cases` needs a decision procedure for the proposition it splits on (lesson 41-04). For two natural numbers there is one, so a split on `a / 60 = b / 60` costs nothing. For two buckets the library supplies none. Core Lean does decide equality of classes whenever the relation itself is decidable (`Quotient.decidableEq`, pinned in `demos/QuotientCards.lean`), but it needs an instance that decides `a ≈ b`, and the library declares none for `minuteSetoid`. So `by_cases` falls back on the classical decision procedure, which every proposition has because of `Classical.choice` (lessons 41-03 and 41-04). The proof therefore says "every proposition is true or false" and nothing about buckets; it would go through unchanged for any type at all. The description's selling point, "without unfolding the quotient", is the flaw: a choice-free proof has to look inside.

**The fix:** decide the question on timestamps, where it is decidable, and carry the answer back to buckets.

```lean
theorem bucket_eq_or_ne (x y : Minute) : x = y ∨ x ≠ y := by
  induction x using Quotient.ind with
  | _ a =>
    induction y using Quotient.ind with
    | _ b =>
      by_cases h : a / 60 = b / 60
      · exact Or.inl (Quotient.sound h)
      · right
        intro e
        exact h (Quotient.exact e)
```

`Quotient.ind` reduces the claim about two buckets to a claim about the buckets of two timestamps `a` and `b`. The split is now on an equation between natural numbers, which `Nat` decides. If the minutes agree, `Quotient.sound` turns "same minute" into equal buckets. If they differ, equal buckets would give "same minute" back through `Quotient.exact`, a contradiction. `./prove axioms` then lists `propext` and `Quot.sound` only. The proof now says how to compute the answer: divide both timestamps by 60 and compare.

**A model review comment:**

> `bucket_eq_or_ne` is true, but the proof brings in `Classical.choice` (see `./prove axioms`), which this library's contract does not allow. `by_cases h : x = y` on two buckets finds no procedure that decides their equality, so it uses the classical one, and the proof would hold for any type without telling us how to compare two buckets. Please take the buckets apart with `Quotient.ind`, split on `a / 60 = b / 60`, which `Nat` decides, and conclude with `Quotient.sound` and `Quotient.exact`.

**How to catch this next time:** run `./prove axioms` before reading a proof in a library with a constructive contract, and treat `by_cases` (or `Classical.em`, or `by_contra`) on a proposition about a quotient, a function or a real number as the first suspect.
