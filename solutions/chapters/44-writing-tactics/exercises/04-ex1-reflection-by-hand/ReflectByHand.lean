-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReflectByHand
Warm-up for lesson 44-04: proof by reflection without a tactic. The file supplies the formula
type of the lesson, its two readings, the truth-table decider and the soundness theorem. Can you
prove Peirce's law, and a statement with three atoms, by writing the formula yourself and letting
Lean evaluate the decider? Nothing here reads a goal for you: no `import Lean`, no tactic.
-/
namespace ReflectByHand

/-! ## The goal as data -/

/-- A statement built from numbered atoms with `∧` and `→`. -/
inductive Formula where
  | atom (i : Nat)
  | and (a b : Formula)
  | imp (a b : Formula)
  deriving Repr

/-- What a formula says, given a proposition for each atom (atoms past the end mean `False`). -/
def Formula.eval (env : List Prop) : Formula → Prop
  | Formula.atom i => env.getD i False
  | Formula.and a b => a.eval env ∧ b.eval env
  | Formula.imp a b => a.eval env → b.eval env

/-- The same reading with a truth value for each atom: a function that runs. -/
def Formula.evalB (v : List Bool) : Formula → Bool
  | Formula.atom i => v.getD i false
  | Formula.and a b => a.evalB v && b.evalB v
  | Formula.imp a b => !a.evalB v || b.evalB v

/-! ## The decider -/

/-- Every list of `n` truth values. -/
def assignments : Nat → List (List Bool)
  | 0 => [[]]
  | n + 1 => (assignments n).flatMap fun v => [true :: v, false :: v]

/-- Is the formula true under every assignment to its first `n` atoms? -/
def Formula.taut (n : Nat) (f : Formula) : Bool :=
  (assignments n).all fun v => f.evalB v

/-! ## Soundness: a `true` from the decider is a proof -/

/-- Reading each proposition as a truth value (classically) agrees with `eval` on atoms. -/
theorem getD_decide (env : List Prop) (i : Nat) :
    (env.map fun p => @decide p (Classical.propDecidable p)).getD i false = true ↔
      env.getD i False := by
  induction env generalizing i with
  | nil => simp
  | cons p ps ih =>
    cases i with
    | zero => simp
    | succ k => simpa using ih k

/-- ... and so on every formula. -/
theorem eval_iff (env : List Prop) :
    ∀ f : Formula,
      f.evalB (env.map fun p => @decide p (Classical.propDecidable p)) = true ↔ f.eval env
  | Formula.atom i => getD_decide env i
  | Formula.and a b => by
    simp only [Formula.evalB, Formula.eval, Bool.and_eq_true, eval_iff env a, eval_iff env b]
  | Formula.imp a b => by
    simp only [Formula.evalB, Formula.eval, Bool.or_eq_true, Bool.not_eq_true',
      ← eval_iff env a, ← eval_iff env b]
    cases a.evalB (env.map fun p => @decide p (Classical.propDecidable p)) <;> simp

/-- Every list of truth values is among the assignments of its length. -/
theorem mem_assignments : ∀ v : List Bool, v ∈ assignments v.length
  | [] => by simp [assignments]
  | b :: v => by
    simp only [assignments, List.length_cons, List.mem_flatMap]
    exact ⟨v, mem_assignments v, by cases b <;> simp⟩

/-- Soundness: if the decider says `true`, the formula holds for these propositions. -/
theorem sound (env : List Prop) (f : Formula) (h : f.taut env.length = true) : f.eval env := by
  rw [← eval_iff]
  unfold Formula.taut at h
  rw [List.all_eq_true] at h
  apply h
  have hlen := mem_assignments (env.map fun p => @decide p (Classical.propDecidable p))
  rwa [List.length_map] at hlen

/-! ## Your proofs -/

/-- Peirce's law, with atoms `p` (atom 0) and `q` (atom 1). -/
theorem peirce_by_hand (p q : Prop) : ((p → q) → p) → p :=
  -- >>> GAP g1 (warm-up): a proof by reflection, written by hand.
  sound [p, q]
    (Formula.imp (Formula.imp (Formula.imp (Formula.atom 0) (Formula.atom 1)) (Formula.atom 0))
      (Formula.atom 0))
    rfl
  -- <<< GAP g1

/-- Three atoms: a rule that needs two facts, used one fact at a time. -/
theorem curry_by_hand (p q r : Prop) : (p ∧ q → r) → p → q → r :=
  -- >>> GAP g2 (warm-up): a proof by reflection, written by hand.
  sound [p, q, r]
    (Formula.imp (Formula.imp (Formula.and (Formula.atom 0) (Formula.atom 1)) (Formula.atom 2))
      (Formula.imp (Formula.atom 0) (Formula.imp (Formula.atom 1) (Formula.atom 2))))
    rfl
  -- <<< GAP g2

end ReflectByHand
