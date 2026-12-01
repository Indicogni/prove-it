-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirstDivisor
AI item 09-ai1. An assistant's search for the first divisor of `n` from `d` on, marked `partial`,
and its theorem, copied unchanged from `output/Proof.lean.txt`. Below them, a copy of the same
search with an `Option` result and `partial_fixpoint`, and the theorem you prove about it. The
file leaves out how fast either search runs.
-/
namespace FirstDivisor

/-- The assistant's search: the first `d`, `d + 1`, … that divides `n`. -/
partial def firstDivisorFrom (n d : Nat) : Nat :=
  if n % d = 0 then d else firstDivisorFrom n (d + 1)

/-- The same search, returning `some` of the divisor it finds, marked `partial_fixpoint`. -/
def firstDivisorOpt (n d : Nat) : Option Nat :=
  if n % d = 0 then some d else firstDivisorOpt n (d + 1)
partial_fixpoint

/-- The copy's search from 2 on 15 finds 3, read off its equation one call at a time. -/
theorem firstDivisorOpt_fifteen : firstDivisorOpt 15 2 = some 3 := by
  rw [firstDivisorOpt]
  show firstDivisorOpt 15 3 = some 3
  rw [firstDivisorOpt]
  rfl

-- >>> GAP helpers (ai): the assistant's way to supply `hdef`, as it would run. Judge it, then replace it. -- @shipped
-- `firstDivisorFrom` is `partial`: its body is hidden from proofs, so no proof of its equation
-- exists. The copy has the same equation as a theorem.
theorem firstDivisorOpt_eq (n d : Nat) :
    firstDivisorOpt n d = if n % d = 0 then some d else firstDivisorOpt n (d + 1) := by
  rw [firstDivisorOpt]
-- <<< GAP helpers

/-- The assistant's theorem: "the search returns a divisor of `n`". Read its hypotheses first. -/
theorem firstDivisorFrom_dvd
    (hdef : ∀ n d, firstDivisorFrom n d = if n % d = 0 then d else firstDivisorFrom n (d + 1))
    (n d : Nat) (hd : d ≤ n) : n % firstDivisorFrom n d = 0 := by
  induction h : n - d generalizing d with
  | zero =>
    rw [hdef]
    split
    · assumption
    · have hdn : d = n := by omega
      subst hdn
      exact absurd (Nat.mod_self d) (by assumption)
  | succ k ih =>
    rw [hdef]
    split
    · assumption
    · exact ih (d + 1) (by omega) (by omega)

/-- Your theorem: what the copy returns divides `n`. It has no `hdef`: the copy's own rule,
`firstDivisorOpt.partial_correctness`, replaces it. -/
theorem firstDivisorOpt_dvd (n d r : Nat) (h : firstDivisorOpt n d = some r) : n % r = 0 := by
  -- >>> GAP g1 (ai): prove the claim for the copy, the way `findFrom_sound` does in the lesson.
  apply firstDivisorOpt.partial_correctness n (fun _ r => n % r = 0) _ d r h
  intro f ih k r hk
  split at hk
  · cases hk
    assumption
  · exact ih (k + 1) r hk
  -- <<< GAP g1

/-- Witness: `firstDivisorOpt_dvd` applied to one real run, the search from 2 on 15. -/
theorem firstDivisorOpt_dvd_witness : 15 % 3 = 0 :=
  firstDivisorOpt_dvd 15 2 3 firstDivisorOpt_fifteen

end FirstDivisor
