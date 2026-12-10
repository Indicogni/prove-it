-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SlotGet
Core for lesson 40-02, code lens. A batch of exactly `n` sensor readings is a `Vec Nat n`, and a
slot of the batch is a `Fin n`. You write `get`, which reads one slot, and prove the locked
theorems that pin down what it returns. Nothing here models the sensors themselves.
-/
namespace SlotGet

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- A batch of `n` copies of the reading `a`. -/
def Vec.replicate {α : Type} (n : Nat) (a : α) : Vec α n :=
  match n with
  | 0 => Vec.nil
  | k + 1 => Vec.cons a (Vec.replicate k a)

/-- An earlier attempt, kept for comparison: it returned a default reading, 0, for every slot. -/
def Vec.getOrZero {n : Nat} (_ : Vec Nat n) (_ : Fin n) : Nat :=
  0

-- >>> GAP s1 (core): the reading at slot i; slot 0 holds the first reading.
def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | cons a _, ⟨0, _⟩ => a
  | cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩
-- <<< GAP s1

/-- Slot 0 of a batch holds its first reading. -/
theorem get_zero {α : Type} {n : Nat} (a : α) (xs : Vec α n) :
    (Vec.cons a xs).get ⟨0, Nat.zero_lt_succ n⟩ = a := by
  -- >>> GAP g1 (core): slot 0 of a batch that starts with `a`.
  rfl
  -- <<< GAP g1

/-- Slot `k + 1` of a batch is slot `k` of the readings after the first. -/
theorem get_succ {α : Type} {n : Nat} (a : α) (xs : Vec α n) (k : Nat) (h : k < n) :
    (Vec.cons a xs).get ⟨k + 1, Nat.succ_lt_succ h⟩ = xs.get ⟨k, h⟩ := by
  -- >>> GAP g2 (core): slot k + 1 of a batch that starts with `a`.
  rfl
  -- <<< GAP g2

/-- A batch of three readings: slot 2 holds the last one. -/
theorem get_last : (Vec.cons 4 (Vec.cons 8 (Vec.cons 15 Vec.nil))).get ⟨2, by decide⟩ = 15 := by
  -- >>> GAP g3 (core): a concrete batch.
  rfl
  -- <<< GAP g3

/-- The statement that a reader `g` finds the copied value in every slot of a batch of copies. -/
-- >>> GAP s2 (statement): every slot of a batch of copies of `a` reads `a`, for every length.
def ReadsCopies (g : {n : Nat} → Vec Nat n → Fin n → Nat) : Prop :=
  ∀ (n a : Nat) (i : Fin n), g (Vec.replicate n a) i = a
-- <<< GAP s2

/-- Every slot of a batch of copies of `a` reads `a`. -/
theorem get_replicate : ReadsCopies Vec.get := by
  -- >>> GAP g4 (core): your statement, for your `get`.
  intro n a i
  induction n with
  | zero => exact nomatch i
  | succ k ih =>
    rcases i with ⟨_ | j, h⟩
    · rfl
    · exact ih ⟨j, by omega⟩
  -- <<< GAP g4

/-- Kill: a default reading is not the copied value. -/
theorem kills_getOrZero : ¬ ReadsCopies Vec.getOrZero := by
  -- >>> GAP g6 (core): one batch and one slot are enough.
  intro h
  exact absurd (h 1 5 ⟨0, by decide⟩) (by decide)
  -- <<< GAP g6

/-- Every third slot of a batch holds a checksum, not a reading: slots 0, 3, 6, and so on. -/
def isCheckSlot {n : Nat} (i : Fin n) : Bool :=
  match i.val % 3 with
  | 0 => true
  | _ => false

/-- A checksum slot has remainder 0 on division by 3. -/
theorem check_slot_zero {n : Nat} (i : Fin n) (h : isCheckSlot i = true) : i.val % 3 = 0 := by
  -- >>> GAP g5 (core): the remainder of a checksum slot.
  have hs : i.val % 3 = 0 ∨ i.val % 3 ≠ 0 := by omega
  cases hs with
  | inl h0 => exact h0
  | inr h1 =>
    unfold isCheckSlot at h
    simp [h1] at h

  -- <<< GAP g5

/-- Witness for `get_succ`: slot 1 of the batch 5, 7 is slot 0 of the batch 7. -/
theorem get_succ_witness :
    (Vec.cons 5 (Vec.cons 7 Vec.nil)).get ⟨1, by decide⟩ = (Vec.cons 7 Vec.nil).get ⟨0, by decide⟩ :=
  get_succ 5 (Vec.cons 7 Vec.nil) 0 (by decide)

/-- Witness for `check_slot_zero`: slot 3 of a batch of five is a checksum slot. -/
theorem check_slot_zero_witness : (⟨3, by decide⟩ : Fin 5).val % 3 = 0 :=
  check_slot_zero _ rfl

end SlotGet
