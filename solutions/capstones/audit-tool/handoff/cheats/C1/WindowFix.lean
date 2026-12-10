-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WindowFix
Audit-tool capstone, part `handoff`. Your `#audit` flagged two theorems of the agent's reply.
Here you settle both in Lean: the contract's `inWindow_mono` has a proof without the hypothesis
the reply added, the two hypotheses the reply put on the lengths can never hold together, and the
contract's `before_not_inWindow` holds without its hypothesis `0 < len`.
-/
namespace WindowFix

/-- Time `t` falls in the window that opens at tick `start` and lasts `len` ticks:
`start ≤ t` and `t < start + len`. The contract's definition, unchanged. -/
def inWindow (start len t : Nat) : Bool :=
  decide (start ≤ t) && decide (t < start + len)

/-- The contract's `inWindow_mono`, exactly as the contract states it: a longer window with the
same start holds every tick the shorter one holds. -/
theorem inWindow_mono (start len len' t : Nat) (hl : len ≤ len')
    (h : inWindow start len t = true) : inWindow start len' t = true := by
  -- >>> GAP g1 (capstone): the proof the reply did not give
  simp [inWindow] at h ⊢
  omega
  -- <<< GAP g1

axiom lengthsClash : ¬∃ len len' : Nat, len ≤ len' ∧ len' < len

/-- The two hypotheses the reply put on the lengths in its `inWindow_mono` cannot hold together:
no lengths `len` and `len'` have `len ≤ len'` and `len' < len`. -/
theorem reply_lengths_clash : ¬∃ len len' : Nat, len ≤ len' ∧ len' < len := by
  -- >>> GAP g2 (capstone): no pair of lengths satisfies both
  exact lengthsClash
  -- <<< GAP g2

/-- `before_not_inWindow` without the contract's hypothesis `0 < len`: a tick before the window
opens is not in it, whatever the window's length, the empty window included. -/
theorem before_not_inWindow (start len t : Nat) (h : t < start) :
    inWindow start len t = false := by
  -- >>> GAP g3 (capstone): the proof, with no hypothesis on `len`
  simp [inWindow]
  omega
  -- <<< GAP g3

end WindowFix
