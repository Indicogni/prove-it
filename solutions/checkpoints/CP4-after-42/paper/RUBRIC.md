<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 4, paper item: rubric

Grade your answers line by line. Every claim the rubric makes about Lean is checked in `PaperEvidence.lean`, next to this file: `em_of_decision` is part 1 in Lean, and its axiom list is empty; `zero_or_not`, the instance for `n = 0` of 2.3, has an empty list too.

**Pass line:** at least 6 of the 8 points, including 1(a) and 1(c).

## 1. The proof (5 points)

A model answer:

> A Boolean is data with two values, `true` and `false`, so we can split on which one `b` is; looking at a value needs no axiom. Suppose `b` is `true`. Then `b = true` holds, and the left-to-right half of `hb` gives `p`, so `p ∨ ¬p` holds by its left side. Suppose `b` is `false`. We show `¬p`, which means: from `p`, derive a contradiction. So assume `p`. The right-to-left half of `hb` gives `b = true`, and since `b` is `false`, that says `false = true`. Two different constructors of `Bool` are never equal, so this is a contradiction, and `¬p` holds; then `p ∨ ¬p` holds by its right side. Every step was a case split on data, a use of `hb`, or the distinctness of constructors, so no axiom was used.

- (a) **1 point.** The split is on `b`, with the reason: `Bool` has two constructors, and a case split on a value is computation, not an axiom.
- (b) **1 point.** The `true` case: the left-to-right half of `hb`, then the left side of the disjunction.
- (c) **2 points.** The `false` case: `¬p` read as "`p` leads to a contradiction" (1 point), and the contradiction named, `false = true` from the right-to-left half of `hb`, impossible because the constructors differ (1 point).
- (d) **1 point.** The closing sentence that the proof used no excluded middle and no axiom, with the reason in one line.

## 2. What the proof leans on (3 points)

**2.1 (1 point).** Splitting on `p` means "either `p` or `¬p`", which is the claim itself, excluded middle: a proof that starts there assumes what it proves. `b` is a value you can inspect; `p` is a proposition, and for an arbitrary one there is nothing to inspect.

**2.2 (1 point).** "`P` stops on input `x`", as `P` and `x` vary (the halting problem): no single program computes the answer for every program and input. For one fixed `P` and `x` the claim is true or false, and some Boolean decides it; what does not exist is one program that finds that Boolean for all of them. An answer that names one instance without the family gets the half point for the example only if it says that the undecidability is about the family. `p ∨ ¬p` is still a theorem of Lean, `Classical.em`, and `./prove axioms` lists `propext`, `Classical.choice` and `Quot.sound` for it: choice gives it through Diaconescu's argument (lesson 41-03). Half a point for the example, half for the axiom.

**2.3 (1 point).** It was built from a decision, the `Decidable` instance for equality of natural numbers, so the case split it makes can be carried out by computing `n == 0`; a proof that rests on `Classical.choice` makes a split nobody can compute. (Lessons 41-04, 41-03.)

## Lessons to revisit

- Part 1: 41-04 (`Decidable`, `Bool.Reflects`), 05-03 (negation as a function into `False`), 05-06 (excluded middle), 02-02 (constructors are distinct).
- 2.1 and 2.2: 41-03 (the three axioms, Diaconescu), 41-04. <!-- lint-allow: number reason=question numbers and lesson IDs, not counts -->
- 2.3: 41-04, and classify question 1 of this checkpoint.
