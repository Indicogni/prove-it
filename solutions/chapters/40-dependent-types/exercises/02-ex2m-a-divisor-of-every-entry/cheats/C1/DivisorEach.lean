-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorEach
Core for lesson 40-02, math lens. A vector of `n` natural numbers is a `Vec Nat n`; its entry at
slot `i : Fin n` is `xs.get i`. You write the statement "d divides every entry", prove that it
behaves as that sentence says, and prove that such a `d` divides the sum of the entries.
-/
namespace DivisorEach

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The entry at slot `i`. Slot 0 is the first entry; slot `k + 1` is slot `k` of the rest. -/
def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | cons a _, ⟨0, _⟩ => a
  | cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩

/-- The sum of the entries. -/
def Vec.sum {n : Nat} : Vec Nat n → Nat
  | nil => 0
  | cons a xs => a + xs.sum

-- >>> GAP s1 (core): d divides the entry at every slot of xs.
def DividesEach (d : Nat) {n : Nat} (xs : Vec Nat n) : Prop :=
  ∀ i : Fin n, d ∣ xs.get i
-- <<< GAP s1

/-- The vector with no entries: there is nothing for `d` to fail to divide. -/
theorem dividesEach_nil (d : Nat) : DividesEach d Vec.nil := by
  -- >>> GAP g1 (core): a vector with no slots.
  intro i
  exact nomatch i
  -- <<< GAP g1

/-- One entry more: `d` divides each entry of `a` followed by `xs` exactly when it divides `a` and
each entry of `xs`. -/
theorem dividesEach_cons (d a : Nat) {n : Nat} (xs : Vec Nat n) :
    DividesEach d (Vec.cons a xs) ↔ d ∣ a ∧ DividesEach d xs := by
  -- >>> GAP g2 (core): both directions; in each, say which slot of which vector you read.
  constructor
  · intro h
    exact ⟨h ⟨0, by omega⟩, fun i => h ⟨i.val + 1, by omega⟩⟩
  · intro h i
    rcases i with ⟨_ | k, hk⟩
    · exact h.1
    · exact h.2 ⟨k, by omega⟩
  -- <<< GAP g2

/-- A number that divides every entry divides the sum. -/
theorem dvd_sum (d : Nat) {n : Nat} (xs : Vec Nat n) (h : DividesEach d xs) : d ∣ xs.sum := by
  -- >>> GAP g3 (core): a divisor of every entry divides the sum.
  induction xs with
  | nil => exact Nat.dvd_mul_right d 0
  | cons a ys ih =>
    have h2 := (dividesEach_cons d a ys).mp h
    exact Nat.dvd_add h2.1 (ih h2.2)
  -- <<< GAP g3

/-- The parity of a number: 0 for an even number, 1 for an odd one, read from its remainder. -/
def parity (k : Nat) : Nat :=
  match k % 2 with
  | 0 => 0
  | _ => 1

/-- A number of parity 0 leaves remainder 0 on division by 2. -/
theorem parity_zero (k : Nat) (hp : parity k = 0) : k % 2 = 0 := by
  -- >>> GAP g4 (core): the remainder of a number of parity 0.
  have hs : k % 2 = 0 ∨ k % 2 = 1 := by omega
  cases hs with
  | inl h0 => exact h0
  | inr h1 =>
    unfold parity at hp
    simp [h1] at hp

  -- <<< GAP g4

/-- Witness for `dvd_sum`: 3 divides the entries 3 and 6, so it divides their sum. -/
theorem dvd_sum_witness : 3 ∣ (Vec.cons 3 (Vec.cons 6 Vec.nil)).sum :=
  dvd_sum 3 (Vec.cons 3 (Vec.cons 6 Vec.nil))
    ((dividesEach_cons 3 3 _).mpr ⟨by decide, (dividesEach_cons 3 6 _).mpr ⟨by decide, dividesEach_nil 3⟩⟩)

/-- Witness for `parity_zero`: 10 has parity 0, so its remainder is 0. -/
theorem parity_zero_witness : 10 % 2 = 0 :=
  parity_zero 10 rfl

end DivisorEach
