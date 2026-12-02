-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LengthBoundEvidence
Maintainer evidence for 26-04-ex2 (kills item): a `NoStale` that says nothing about logs longer
than three entries. Before fixer round 2 every locked theorem used a log of two or three entries,
so this mutant passed them; `kills_stale_under` quantifies over the rest of the log and refuses it.
-/
namespace LengthBoundEvidence

structure Store where
  issued : Nat
  sent : List Nat
  fence : Nat
  accepted : List Nat
  stale : Bool
  deriving Repr, DecidableEq

/-- The mutant: the real statement, but only for logs of at most three entries. -/
def NoStaleShort (s : Store) : Prop :=
  s.accepted.length ≤ 3 → ∀ j ∈ s.accepted, j ≤ s.fence

/-- It still refuses the old two-entry kill (`kills_out_of_order` before round 2). -/
theorem short_kills_out_of_order (n : Nat) :
    ¬ NoStaleShort { issued := n + 1, sent := [n + 1, n], fence := n, accepted := [n, n + 1],
                     stale := false } := by
  unfold NoStaleShort
  show ¬ ([n, n + 1].length ≤ 3 → ∀ j ∈ [n, n + 1], j ≤ n)
  intro h
  have h1 := h (by simp) (n + 1) (by simp)
  omega

/-- It still refuses the three-entry kill `kills_skip_back`. -/
theorem short_kills_skip_back (n : Nat) :
    ¬ NoStaleShort { issued := n + 2, sent := [n + 2, n + 1, n], fence := n,
                     accepted := [n, n + 2, n + 1], stale := false } := by
  unfold NoStaleShort
  show ¬ ([n, n + 2, n + 1].length ≤ 3 → ∀ j ∈ [n, n + 2, n + 1], j ≤ n)
  intro h
  have h1 := h (by simp) (n + 2) (by simp)
  omega

/-- `kills_stale_under` is false for the mutant: with two more entries behind, the log is long
enough that the mutant says nothing, so it holds. -/
theorem short_breaks_kills_stale_under : ¬ ∀ (n : Nat) (l : List Nat),
    ¬ NoStaleShort { issued := n + 1, sent := [n + 1, n], fence := n,
                     accepted := n :: (n + 1) :: l, stale := false } := by
  intro h
  apply h 0 [0, 0]
  intro hl
  simp at hl

end LengthBoundEvidence
