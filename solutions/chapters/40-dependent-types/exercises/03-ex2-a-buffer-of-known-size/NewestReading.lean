-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NewestReading
Core 40-03-ex2 (code). A sensor buffer keeps its readings in a vector, oldest first, so the newest
reading is the last value. You write `Vec.last`, then prove what it does: on short batches, on a
batch with one more reading pushed at the end, against the batch total, and on a buffer whose size
comes from the configuration. The file models counts and values only, not time stamps.
-/
namespace NewestReading

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- Add up the values: the batch total. -/
def Vec.sum {n : Nat} : Vec Nat n → Nat
  | nil => 0
  | cons a xs => a + xs.sum

/-- Push a reading at the end: it becomes the newest. -/
def Vec.snoc {α : Type} {n : Nat} : Vec α n → α → Vec α (n + 1)
  | nil, a => cons a nil
  | cons b xs, a => cons b (xs.snoc a)

/-- An earlier attempt, kept for comparison: it returns the first reading of the batch. -/
def Vec.first {n : Nat} : Vec Nat (n + 1) → Nat
  | cons a _ => a

/-- The newest reading: the last value of a vector that has at least one. The type asks for a
length of the form `n + 1`, so there is no empty case to answer. Keep this header as it is. -/
-- >>> GAP s1 (core): the last value of a vector with at least one value.
def Vec.last {α : Type} : {n : Nat} → Vec α (n + 1) → α
  | _, cons a nil => a
  | _, cons _ (cons b rest) => (cons b rest).last
-- <<< GAP s1

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- A batch of one reading: that reading is the newest. -/
theorem last_single {α : Type} (a : α) : (Vec.cons a Vec.nil).last = a := by
  -- >>> GAP g1 (core): both sides compute to the same value.
  rfl
  -- <<< GAP g1

/-- A reading in front of a non-empty batch does not change the newest reading. -/
theorem last_cons {α : Type} {n : Nat} (a : α) (xs : Vec α (n + 1)) :
    (Vec.cons a xs).last = xs.last := by
  -- >>> GAP g2 (core): `xs` has at least one value; take it apart.
  cases xs with
  | cons b rest => rfl
  -- <<< GAP g2

/-- Three readings, 1, 2 and 3, the newest last. -/
theorem last_three : (Vec.cons 1 (Vec.cons 2 (Vec.cons 3 Vec.nil))).last = 3 := by
  -- >>> GAP g3 (core): both sides compute to the same number.
  rfl
  -- <<< GAP g3

/-- The statement that a reader `l` returns the reading pushed last onto any batch. -/
-- >>> GAP s2 (statement): the reading added at the end of any batch is what `l` returns.
def ReadsNewest (l : {n : Nat} → Vec Nat (n + 1) → Nat) : Prop :=
  ∀ {n : Nat} (xs : Vec Nat n) (a : Nat), l (xs.snoc a) = a
-- <<< GAP s2

/-- The reading pushed last is the newest. -/
theorem last_snoc : ReadsNewest Vec.last := by
  -- >>> GAP g4 (core): your statement, for your `last`.
  intro n xs a
  induction xs with
  | nil => rfl
  | cons b ys ih => simp only [Vec.snoc, last_cons, ih]
  -- <<< GAP g4

/-- Kill: the first reading is not the one pushed last. -/
theorem kills_first : ¬ ReadsNewest Vec.first := by
  -- >>> GAP g7 (core): one short batch is enough.
  intro h
  exact absurd (h (Vec.cons 1 Vec.nil) 2) (by decide)
  -- <<< GAP g7

/-- The newest reading is at most the batch total. Can you induct on `xs` here? -/
theorem last_le_sum {n : Nat} (xs : Vec Nat (n + 1)) : xs.last ≤ xs.sum := by
  -- >>> GAP g5 (core): the newest reading is at most the batch total.
  induction n with
  | zero =>
    cases xs with
    | cons a rest =>
      cases rest
      simp [last_single, Vec.sum]
  | succ k ih =>
    cases xs with
    | cons a rest =>
      rw [last_cons]
      have hr := ih rest
      simp only [Vec.sum]
      omega
  -- <<< GAP g5

/-- The buffer's size comes from the configuration: `cap`, which `h` says is `k + 1`. `buf.last`
does not even typecheck, because `buf` has type `Vec Nat cap`. So the statement says: the same
readings, seen as a vector of length `k + 1`, have a newest reading at most their total. -/
theorem config_last {cap k : Nat} (buf : Vec Nat cap) (h : cap = k + 1) :
    ∃ ys : Vec Nat (k + 1), ys.toList = buf.toList ∧ ys.last ≤ ys.sum := by
  -- >>> GAP g6 (core): `cap` hides in the type of `buf`; replace it everywhere at once.
  cases h
  exact ⟨buf, rfl, last_le_sum buf⟩
  -- <<< GAP g6

/-- Witness: `config_last` on a real buffer of two readings, configured for `1 + 1`. -/
theorem config_last_witness :
    ∃ ys : Vec Nat (1 + 1), ys.toList = (Vec.cons 5 (Vec.cons 2 Vec.nil)).toList ∧
      ys.last ≤ ys.sum :=
  config_last (k := 1) (Vec.cons 5 (Vec.cons 2 Vec.nil)) rfl

end NewestReading
