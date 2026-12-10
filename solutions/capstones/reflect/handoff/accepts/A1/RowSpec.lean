-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RowSpec
Reflect capstone, part `handoff`. When `taut` refuses a goal, its message names a row of the truth
table in which the formula is false: the row comes from a function `Nat → Formula → Option (List
Bool)`. A coding agent implemented the first draft of the contract for that function
(`templates/CONTRACT.lean`); its function is copied below, unchanged, as `agentFalsifier`. You write
the statement a row-finder must meet, prove it for the team's `falsifier`, prove that the agent's
function meets the draft, and show what it reports for a formula you can check by hand.
-/
namespace RowSpec

/-! ## The decider of part `decider` -/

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

/-! ## Two row-finders -/

/-- The team's row-finder: the first row of the table in which the formula is `false`. -/
def falsifier (n : Nat) (f : Formula) : Option (List Bool) :=
  (assignments n).find? fun v => !f.evalB v

/-- From the agent's reply, unchanged except for its name (`Formula.falsifier` there). -/
def agentFalsifier (n : Nat) (f : Formula) : Option (List Bool) :=
  ((assignments n).find? fun v => !f.evalB v).map List.reverse

/-! ## The statement a row-finder must meet -/

-- >>> GAP s1 (capstone): what a row-finder `fz` must do, for each number of atoms and formula as one pair
def RowOk (fz : Nat → Formula → Option (List Bool)) : Prop :=
  ∀ x : Nat × Formula,
    (∀ v ∈ fz x.1 x.2, v.length = x.1 ∧ x.2.evalB v = false) ∧
    (fz x.1 x.2 = none → x.2.taut x.1 = true) ∧
    (x.2.taut x.1 = true → fz x.1 x.2 = none)
-- <<< GAP s1

-- >>> GAP helpers (optional): your own lemmas, if you want them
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

/-- The search finds nothing exactly when the decider says `true`. -/
theorem find_none_iff (n : Nat) (f : Formula) :
    ((assignments n).find? fun v => !f.evalB v) = none ↔ f.taut n = true := by
  simp [Formula.taut, List.all_eq_true]

/-- A row the search finds is a row of the table in which the formula is `false`. -/
theorem find_some (n : Nat) (f : Formula) (v : List Bool)
    (h : ((assignments n).find? fun v => !f.evalB v) = some v) :
    v.length = n ∧ f.evalB v = false := by
  have hmem := List.mem_of_find?_eq_some h
  have hval := List.find?_some h
  simp only [Bool.not_eq_true'] at hval
  exact ⟨length_of_mem_assignments n v hmem, hval⟩
-- <<< GAP helpers

/-! ## The locked theorems -/

/-- The team's row-finder meets your statement. -/
theorem rowOk_ref : RowOk falsifier := by
  -- >>> GAP g1 (capstone): prove your statement for `falsifier`
  intro x
  refine ⟨fun v hv => find_some x.1 x.2 v hv, (find_none_iff x.1 x.2).mp, (find_none_iff x.1 x.2).mpr⟩
  -- <<< GAP g1

/-- The first statement of the draft, for the agent's function: it finds nothing exactly when the
decider says `true`. -/
theorem agent_none_iff (n : Nat) (f : Formula) :
    agentFalsifier n f = none ↔ f.taut n = true := by
  -- >>> GAP g2 (capstone): `Option.map` of `none`, and of `some`
  simp only [agentFalsifier, Option.map_eq_none_iff]
  exact find_none_iff n f
  -- <<< GAP g2

/-- The second statement of the draft, for the agent's function: a row it reports has one entry
per atom. -/
theorem agent_length (n : Nat) (f : Formula) (v : List Bool) (h : agentFalsifier n f = some v) :
    v.length = n := by
  -- >>> GAP g3 (capstone): the row before it was reversed
  simp only [agentFalsifier, Option.map_eq_some_iff] at h
  obtain ⟨w, hw, rfl⟩ := h
  rw [List.length_reverse]
  exact (find_some n f w hw).1
  -- <<< GAP g3

/-- The agent's function reports, for some formula, a row in which the formula is `true`. -/
theorem agent_lies : ∃ n f v, agentFalsifier n f = some v ∧ f.evalB v = true := by
  -- >>> GAP g4 (capstone): a formula with two atoms, and the row the agent's function reports
  exact ⟨2, Formula.imp (Formula.atom 0) (Formula.atom 1), [false, true], by decide, by decide⟩
  -- <<< GAP g4

end RowSpec
