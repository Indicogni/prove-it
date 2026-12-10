-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (AUTHORING §7.10): with `DividesEach` replaced by `True`, the locked
-- `dividesEach_cons` is false: 2 does not divide the entry 1 of the vector with one entry, 1.
theorem DivisorEach.refute_dividesEach_cons_true :
    ¬ (∀ (d a : Nat) {n : Nat} (xs : DivisorEach.Vec Nat n),
      DivisorEach.DividesEach d (DivisorEach.Vec.cons a xs) ↔
        d ∣ a ∧ DivisorEach.DividesEach d xs) := by
  intro h
  have h2 := (h 2 1 DivisorEach.Vec.nil).mp (by unfold DivisorEach.DividesEach; trivial)
  exact absurd h2.1 (by decide)
