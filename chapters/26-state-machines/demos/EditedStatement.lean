-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EditedStatement
A contract promised `handle_monotone`: whenever the storage's write handler accepts a write, the
fence does not go down. An agent's reply proves a theorem of that name, with one hypothesis more.
The theorem below it was written against the contract. What happens to it?
-/
namespace EditedStatement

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

/-- The agent's version of the contract's `handle_monotone`, with the extra hypothesis `hk`. -/
theorem handle_monotone (s t : Store) (k : Nat) (hk : s.fence ≤ k) (h : handle s k = some t) :
    s.fence ≤ t.fence := by
  unfold handle at h
  split at h
  · cases h
    exact hk
  · cases h

/-- Written against the contract: two accepted writes in a row never lower the fence. -/
theorem two_writes (s t u : Store) (j k : Nat) (h1 : handle s j = some t)
    (h2 : handle t k = some u) : s.fence ≤ u.fence :=
  Nat.le_trans (handle_monotone s t j h1) (handle_monotone t u k h2)

end EditedStatement
