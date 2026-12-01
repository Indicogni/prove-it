-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PairsInduct
What Lean builds from the definition of `pairs` (lesson 08-05). Its equations start with `[]`,
`[x]` and `x :: y :: rest`, so a rewrite with `pairs` cannot open `pairs (x :: rest)` while
`rest` is unknown. From the same definition Lean derives an induction principle with one case
per equation, and `#print axioms` shows what that principle rests on.
-/
namespace PairsInduct

/-- The number of elements: none in `[]`, one more than the rest in `x :: rest`. -/
def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: rest => length rest + 1

/-- Pairs taken from the front, two elements at a time; a last odd element is left over. -/
def pairs {α : Type} : List α → Nat
  | [] => 0
  | [_] => 0
  | _ :: _ :: rest => pairs rest + 1

/--
error: Failed to rewrite using equation theorems for `pairs`

Hint: Try rewriting with `PairsInduct.pairs.eq_def`
-/
#guard_msgs (whitespace := lax) in
example {α : Type} (x : α) (rest : List α) : pairs (x :: rest) ≤ length rest := by
  rw [pairs]

/--
info: @pairs.induct : ∀ {α : Type} (motive : List α → Prop),
  motive [] →
    (∀ (head : α), motive [head]) →
      (∀ (head head_1 : α) (rest : List α), motive rest → motive (head :: head_1 :: rest)) →
        ∀ (a : List α), motive a
-/
#guard_msgs (whitespace := lax) in
#check @pairs.induct

/-- info: 'PairsInduct.pairs.induct' does not depend on any axioms -/
#guard_msgs in
#print axioms pairs.induct

end PairsInduct
