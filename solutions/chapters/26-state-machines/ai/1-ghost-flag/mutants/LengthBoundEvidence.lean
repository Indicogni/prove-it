-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LengthBoundEvidence
Maintainer evidence for 26-ai1 (kills): a `NoRollback` that says nothing about histories longer
than three entries. Before fixer round 2 every locked theorem used a history of two or three
entries, so this mutant passed them; `kills_rollback_under` quantifies over the rest of the
history and refuses it.
-/
namespace LengthBoundEvidence

structure Replica where
  published : Nat
  current : Nat
  history : List Nat
  rolledBack : Bool
  deriving Repr, DecidableEq

/-- The mutant: the real statement, but only for histories of at most three entries. -/
def NoRollbackShort (s : Replica) : Prop :=
  s.history.length ≤ 3 → ∀ v ∈ s.history, v ≤ s.current

/-- It still refuses the two-entry kill `kills_family`. -/
theorem short_kills_family (n : Nat) :
    ¬ NoRollbackShort { published := n + 1, current := n, history := [n, n + 1],
                        rolledBack := false } := by
  unfold NoRollbackShort
  show ¬ ([n, n + 1].length ≤ 3 → ∀ v ∈ [n, n + 1], v ≤ n)
  intro h
  have h1 := h (by simp) (n + 1) (by simp)
  omega

/-- `kills_rollback_under` is false for the mutant: with two more entries behind, it says nothing. -/
theorem short_breaks_kills_rollback_under : ¬ ∀ (n : Nat) (l : List Nat),
    ¬ NoRollbackShort { published := n + 1, current := n, history := n :: (n + 1) :: l,
                        rolledBack := false } := by
  intro h
  apply h 0 [0, 0]
  intro hl
  simp at hl

end LengthBoundEvidence
