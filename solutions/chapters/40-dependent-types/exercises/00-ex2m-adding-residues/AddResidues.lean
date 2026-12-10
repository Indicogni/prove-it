-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AddResidues
Core 40-00-ex2m. Residues modulo a positive divisor `d` are the values of `Fin d.1`. You write
`addRes`, the sum of two residues, and prove the locked theorems that pin down what it must do.
Nothing here uses Mathlib's `ZMod`; everything is core `Nat` and `Fin`.
-/
namespace AddResidues

/-- The sum of the residues `a` and `b` modulo `d`: the remainder of `a + b` on division by `d`,
as a residue again. -/
-- >>> GAP s1 (core): build the sum as a number below `d.1`, with its proof.
def addRes (d : {d : Nat // 0 < d}) (a b : Fin d.1) : Fin d.1 :=
  ⟨(a.val + b.val) % d.1, Nat.mod_lt _ d.2⟩
-- <<< GAP s1

/-- The number inside the sum is the remainder of the sum of the numbers. -/
theorem addRes_val (d : {d : Nat // 0 < d}) (a b : Fin d.1) :
    (addRes d a b).val = (a.val + b.val) % d.1 := by
  -- >>> GAP g1 (core): read the number inside your pair.
  rfl
  -- <<< GAP g1

/-- Modulo 5, the residues 3 and 4 add up to 2. -/
theorem addRes_3_4_mod_5 :
    (addRes ⟨5, by decide⟩ ⟨3, by decide⟩ ⟨4, by decide⟩).val = 2 := by
  -- >>> GAP g2 (core): both sides are closed terms.
  rfl
  -- <<< GAP g2

/-- Modulo 7, the residues 2 and 3 add up to 5: nothing wraps. -/
theorem addRes_2_3_mod_7 :
    (addRes ⟨7, by decide⟩ ⟨2, by decide⟩ ⟨3, by decide⟩).val = 5 := by
  -- >>> GAP g3 (core): both sides are closed terms.
  rfl
  -- <<< GAP g3

/-- An earlier attempt, kept for comparison: it subtracted `b` where it should have added it. -/
def subRes (d : {d : Nat // 0 < d}) (a b : Fin d.1) : Fin d.1 :=
  ⟨(a.val + (d.1 - b.val)) % d.1, Nat.mod_lt _ d.2⟩

/-- The statement that an operation `op` on residues does not depend on the order of its two
residues. -/
-- >>> GAP s2 (statement): the order of the two residues never changes the result's number.
def OrderFree (op : (d : {d : Nat // 0 < d}) → Fin d.1 → Fin d.1 → Fin d.1) : Prop :=
  ∀ d a b, (op d a b).val = (op d b a).val
-- <<< GAP s2

/-- The order of the two residues does not matter. -/
theorem addRes_comm : OrderFree addRes := by
  -- >>> GAP g4 (core): your statement, for your `addRes`.
  intro d a b
  rw [addRes_val, addRes_val, Nat.add_comm]
  -- <<< GAP g4

/-- Kill: subtracting depends on the order. -/
theorem kills_subRes : ¬ OrderFree subRes := by
  -- >>> GAP g5 (core): one divisor and two residues are enough.
  intro h
  exact absurd (h ⟨5, by decide⟩ ⟨1, by decide⟩ ⟨0, by decide⟩) (by decide)
  -- <<< GAP g5

end AddResidues
