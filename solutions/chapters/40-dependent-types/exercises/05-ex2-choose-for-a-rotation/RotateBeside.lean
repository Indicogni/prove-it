-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RotateBeside
Core 40-05-ex2. A ring buffer of sensor readings is read out starting at cell `k`, so the batch is
rotated left by `k` places. You write that rotation on plain lists, the design with no length in
the type, and prove the facts that pin it down, the length theorem included. The file says
nothing about how fast the rotation runs.
-/
namespace RotateBeside

/-- Rotate the readings left by `k` places, one place at a time: one place moves the first
reading to the back, and an empty batch stays empty. What happens when `k` is larger than the
batch? -/
-- >>> GAP s1 (core): rotate left by `k` places, one place at a time.
def rotateBy {α : Type} (k : Nat) (xs : List α) : List α :=
  match k, xs with
  | 0, ys => ys
  | _ + 1, [] => []
  | j + 1, a :: as => rotateBy j (as ++ [a])
-- <<< GAP s1

/-- An earlier attempt, kept for comparison: it drops the first reading and ignores `k`. -/
def dropFirst (_k : Nat) (xs : List Nat) : List Nat :=
  match xs with
  | [] => []
  | _ :: as => as

/-- The statement the plain design owes: a rotation `r` keeps the number of readings. In the
vector design this fact would be the type of `rotateBy`; here you write it. -/
-- >>> GAP s2 (statement): `r` keeps the number of readings, for every `k` and every batch.
def KeepsLength (r : Nat → List Nat → List Nat) : Prop :=
  ∀ (k : Nat) (xs : List Nat), (r k xs).length = xs.length
-- <<< GAP s2

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- One place: the first reading moves to the back. -/
theorem rotateBy_one : rotateBy 1 [3, 5, 7] = [5, 7, 3] := by
  -- >>> GAP g1 (core): both sides compute to the same list.
  rfl
  -- <<< GAP g1

/-- Two places. -/
theorem rotateBy_two : rotateBy 2 [3, 5, 7] = [7, 3, 5] := by
  -- >>> GAP g2 (core): both sides compute to the same list.
  rfl
  -- <<< GAP g2

/-- Four places on a batch of three: once round, then one place more. -/
theorem rotateBy_four : rotateBy 4 [3, 5, 7] = [5, 7, 3] := by
  -- >>> GAP g3 (core): both sides compute to the same list.
  rfl
  -- <<< GAP g3

/-- One place on a batch of two: the two readings swap. -/
theorem rotateBy_one_pair : rotateBy 1 [1, 2] = [2, 1] := by
  -- >>> GAP g8 (core): both sides compute to the same list.
  rfl
  -- <<< GAP g8

/-- Rotating by zero places changes nothing, for every batch. -/
theorem rotateBy_zero {α : Type} (xs : List α) : rotateBy 0 xs = xs := by
  -- >>> GAP g4 (core): rotating by zero places.
  rfl
  -- <<< GAP g4

/-- The empty batch stays empty, however far it is rotated. -/
theorem rotateBy_nil {α : Type} (k : Nat) : rotateBy k ([] : List α) = [] := by
  -- >>> GAP g5 (core): the empty batch, rotated by any number of places.
  cases k <;> rfl
  -- <<< GAP g5

/-- Your rotation meets your statement. -/
theorem length_rotateBy : KeepsLength rotateBy := by
  -- >>> GAP g6 (core): for every number of places and every batch.
  intro k
  induction k with
  | zero => intro xs; rfl
  | succ k ih =>
    intro xs
    cases xs with
    | nil => rfl
    | cons a as => simp [rotateBy, ih]
  -- <<< GAP g6

/-- Kill: the earlier attempt does not meet your statement. -/
theorem kills_dropFirst : ¬ KeepsLength dropFirst := by
  -- >>> GAP g7 (core): one batch is enough.
  intro h
  exact absurd (h 0 [3]) (by decide)
  -- <<< GAP g7

end RotateBeside
