-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DriftFix
Read-the-state item for lesson 26-05. `demos/EditedStatement.lean` holds an agent's
`handle_monotone` with one hypothesis more than the contract's, and a caller written against the
contract that no longer builds. Here the statement is the contract's, locked, and the caller is
the same. The proof is yours.
-/
namespace DriftFix

/-- The storage: the newest token issued, every token sent, the fence, and the accepted tokens. -/
structure Store where
  issued : Nat
  sent : List Nat
  fence : Nat
  accepted : List Nat
  deriving Repr, DecidableEq

/-- The agent's write handler: accept a write sent under token `k` if `k` is at least the fence. -/
def handle (s : Store) (k : Nat) : Option Store :=
  if k ∈ s.sent ∧ s.fence ≤ k then some { s with fence := k, accepted := k :: s.accepted }
  else none

-- >>> GAP g1 (read-state): the contract's statement, with no extra hypothesis.
theorem handle_monotone (s t : Store) (k : Nat) (h : handle s k = some t) :
    s.fence ≤ t.fence := by
  unfold handle at h
  split at h
  · rename_i hc
    cases h
    exact hc.2
  · cases h
-- <<< GAP g1

/-- Written against the contract: two accepted writes in a row never lower the fence. -/
theorem two_writes (s t u : Store) (j k : Nat) (h1 : handle s j = some t)
    (h2 : handle t k = some u) : s.fence ≤ u.fence :=
  Nat.le_trans (handle_monotone s t j h1) (handle_monotone t u k h2)

/-- Witness: after two leases, the write under token 1 arrives, and the handler accepts it. -/
theorem handle_monotone_witness :
    ({ issued := 2, sent := [2, 1], fence := 0, accepted := [] } : Store).fence ≤ 1 :=
  handle_monotone { issued := 2, sent := [2, 1], fence := 0, accepted := [] }
    { issued := 2, sent := [2, 1], fence := 1, accepted := [1] } 1 rfl

/-- Witness: the write under token 1 arrives, then the one under token 2; both are accepted. -/
theorem two_writes_witness :
    ({ issued := 2, sent := [2, 1], fence := 0, accepted := [] } : Store).fence ≤ 2 :=
  two_writes { issued := 2, sent := [2, 1], fence := 0, accepted := [] }
    { issued := 2, sent := [2, 1], fence := 1, accepted := [1] }
    { issued := 2, sent := [2, 1], fence := 2, accepted := [2, 1] } 1 2 rfl rfl

end DriftFix
