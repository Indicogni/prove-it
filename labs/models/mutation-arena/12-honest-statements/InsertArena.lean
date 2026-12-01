-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InsertArena
Source of the 12-04 Mutation Arena: the honest `orderedInsert` and four statements about any such
function, decided on the sample inputs for it and for each wrong version.
-/
namespace InsertArena

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

instance (ys : List Nat) : Decidable (Sorted ys) := by unfold Sorted; infer_instance

/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys

/-- The sample inputs: a value `p.1` and a list `p.2`. All lists but the last are sorted. -/
def inputs : List (Nat × List Nat) :=
  [(0, []), (5, []), (0, [1, 2]), (2, [1, 3]), (3, [1, 2]), (2, [2, 2]), (1, [1, 2, 3]),
   (4, [1, 2, 3]), (3, [3, 1])]

/-- If the list is sorted, so is the result. -/
def keepsSorted (f : Nat → List Nat → List Nat) : Prop :=
  ∀ p : Nat × List Nat, Sorted p.2 → Sorted (f p.1 p.2)

/-- The result is one element longer than the list. -/
def oneLonger (f : Nat → List Nat → List Nat) : Prop :=
  ∀ p : Nat × List Nat, (f p.1 p.2).length = p.2.length + 1

/-- The inserted value occurs once more in the result than in the list. -/
def oneMoreX (f : Nat → List Nat → List Nat) : Prop :=
  ∀ p : Nat × List Nat, (f p.1 p.2).count p.1 = p.2.count p.1 + 1

/-- All three at once. -/
def allThree (f : Nat → List Nat → List Nat) : Prop :=
  ∀ p : Nat × List Nat, (Sorted p.2 → Sorted (f p.1 p.2)) ∧
    (f p.1 p.2).length = p.2.length + 1 ∧ (f p.1 p.2).count p.1 = p.2.count p.1 + 1

end InsertArena
