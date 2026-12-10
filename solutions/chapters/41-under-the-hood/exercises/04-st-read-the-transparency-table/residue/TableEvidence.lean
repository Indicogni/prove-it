-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TableEvidence
Protected evidence for the answer key of 41-04-st: each of the five (tactic, definition) pairs the
item asks about, run on the item's own definitions. A pair that closes is an `example`; a pair that
fails is pinned with `#guard_msgs`.
-/
namespace TableEvidence

def triple (n : Nat) : Nat := n + n + n

@[reducible] def tripleR (n : Nat) : Nat := n + n + n

@[irreducible] def tripleI (n : Nat) : Nat := n + n + n

-- 1. `exact h` on an ordinary definition: closes.
example (n : Nat) (h : n + n + n = 6) : triple n = 6 := by
  exact h

-- 2. `rw [h]` on a reducible definition: fails.
/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  n + n + n
in the target expression
  tripleR n = 6

n : Nat
h : n + n + n = 6
⊢ tripleR n = 6
-/
#guard_msgs in
example (n : Nat) (h : n + n + n = 6) : tripleR n = 6 := by
  rw [h]

-- 3. `simp only [h]` on a reducible definition: closes.
example (n : Nat) (h : n + n + n = 6) : tripleR n = 6 := by
  simp only [h]

-- 4. `simp only [h]` on an ordinary definition: fails.
/-- error: `simp` made no progress -/
#guard_msgs in
example (n : Nat) (h : n + n + n = 6) : triple n = 6 := by
  simp only [h]

-- 5. `decide` on an irreducible definition at a closed input: fails.
/--
error: Tactic `decide` failed to reduce
  @decide (tripleI 2 = 6) (instDecidableEqNat (tripleI 2) 6)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
  (tripleI 2).beq 6
-/
#guard_msgs in
example : tripleI 2 = 6 := by
  decide

end TableEvidence
