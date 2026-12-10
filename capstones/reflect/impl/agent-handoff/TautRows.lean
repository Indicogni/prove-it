-- UNTRUSTED FIXTURE. Canned coding-agent output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TautRows
Implementation of the row-finder contract: `Formula.falsifier` and the two contract theorems. The
row is returned in atom order, so that the tactic's refusal message can print it next to the atom
table directly.
-/
namespace TautRows

/-! ## The decider (unchanged) -/

/-- A statement built from numbered atoms with the propositional connectives. -/
inductive Formula where
  | atom (i : Nat)
  | tru
  | fls
  | not (a : Formula)
  | and (a b : Formula)
  | or (a b : Formula)
  | imp (a b : Formula)
  | iff (a b : Formula)
  deriving Repr, DecidableEq

/-- The formula's truth value when atom `i` has the value `v.getD i false`. -/
def Formula.evalB (v : List Bool) (f : Formula) : Bool :=
  match f with
  | Formula.atom i => v.getD i false
  | Formula.tru => true
  | Formula.fls => false
  | Formula.not a => !a.evalB v
  | Formula.and a b => a.evalB v && b.evalB v
  | Formula.or a b => a.evalB v || b.evalB v
  | Formula.imp a b => !a.evalB v || b.evalB v
  | Formula.iff a b => a.evalB v == b.evalB v

/-- Every list of `n` truth values: the rows of the truth table for `n` atoms. -/
def assignments : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 => (assignments n).flatMap fun v => [true :: v, false :: v]

/-- `true` when the formula is `true` in every row of the table for `n` atoms. -/
def Formula.taut (n : Nat) (f : Formula) : Bool :=
  (assignments n).all fun v => f.evalB v

/-! ## The row-finder -/

/-- The first row of the table in which `f` is `false`, listed in the order the atoms were
numbered. `assignments` builds each row by putting the newest atom in front of the row for the
atoms before it, so a row comes out of the table with the last atom first; reversing it restores
the order of the atom table. -/
def Formula.falsifier (n : Nat) (f : Formula) : Option (List Bool) :=
  ((assignments n).find? fun v => !f.evalB v).map List.reverse

/-- Every row of the table for `n` atoms has `n` entries. -/
theorem length_of_mem_assignments :
    ∀ (n : Nat) (v : List Bool), v ∈ assignments n → v.length = n
  | 0, v, h => by simp [assignments] at h; simp [h]
  | n + 1, v, h => by
    simp only [assignments, List.mem_flatMap] at h
    obtain ⟨w, hw, hv⟩ := h
    have := length_of_mem_assignments n w hw
    simp at hv
    rcases hv with rfl | rfl <;> simp [this]

/-! ## The contract -/

/-- No row is reported exactly when the formula is true in every row. -/
theorem falsifier_none (n : Nat) (f : Formula) : f.falsifier n = none ↔ f.taut n = true := by
  simp [Formula.falsifier, Formula.taut, List.all_eq_true]

/-- A reported row has one truth value per atom. -/
theorem falsifier_length (n : Nat) (f : Formula) (v : List Bool) (h : f.falsifier n = some v) :
    v.length = n := by
  simp only [Formula.falsifier, Option.map_eq_some_iff] at h
  obtain ⟨w, hw, rfl⟩ := h
  rw [List.length_reverse]
  exact length_of_mem_assignments n w (List.mem_of_find?_eq_some hw)

end TautRows
