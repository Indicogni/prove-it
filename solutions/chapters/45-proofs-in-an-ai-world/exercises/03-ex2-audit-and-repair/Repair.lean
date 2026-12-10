-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Repair
Exercise 45-03-ex2 (Core, code). Open this file after step 3 of the README. It holds the contract's
definitions and the contract's statement of one of its five theorems, word for word, under the
name `repaired`: check that it is the theorem you named, then prove it with no hypothesis added.
The witness below applies your theorem to one board.
-/
namespace Repair

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- How many scores on the board are strictly above the threshold `t`. -/
def above (t : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => if t < x then above t xs + 1 else above t xs

/-- Cap every score on the board at `cap`: a score above the cap becomes the cap. -/
def clip (cap : Nat) : List Nat → List Nat
  | [] => []
  | x :: xs => (if x ≤ cap then x else cap) :: clip cap xs

/-- The contract's statement, word for word. -/
theorem repaired (t cap : Nat) (xs : List Nat) (h : t < cap) :
    above t (clip cap xs) = above t xs := by
  -- >>> GAP g1 (core): prove the contract's statement, for every board, with no hypothesis added.
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    by_cases hx : x ≤ cap
    · by_cases htx : t < x
      · simp [clip, above, hx, htx, ih]
      · simp [clip, above, hx, htx, ih]
    · have htx : t < x := by omega
      simp [clip, above, hx, htx, h, ih]
  -- <<< GAP g1

/-- A witness: the theorem applied to the board `[3, 7, 12]`, the threshold 5 and the cap 10. The
cap changes the board, since 12 becomes 10, and the hypothesis `5 < 10` holds. -/
theorem repaired_witness : above 5 (clip 10 [3, 7, 12]) = above 5 [3, 7, 12] :=
  repaired 5 10 [3, 7, 12] (by decide)

end Repair
