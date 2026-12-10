-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT (reference): the time window, tightened
The protected reference contract of the audit-tool capstone's hand-off: the first draft of
`capstones/audit-tool/templates/CONTRACT.lean` with the hypothesis `hlen : 0 < len` removed from
`before_not_inWindow`. No proof needs it (`#audit` and `ai-check` both report it unused in the
reply), and with it the draft asked for less than the team needs: a tick before an empty window
is not in it either. `--reference` and `check --all` rerun the hand-off's `ai-check` evidence
against this file.
-/
namespace WindowContract

/-- Time `t` falls in the window that opens at tick `start` and lasts `len` ticks:
`start ≤ t` and `t < start + len`. -/
def inWindow (start len t : Nat) : Bool :=
  decide (start ≤ t) && decide (t < start + len)

/-- A window that lasts at least one tick holds the tick it opens at. -/
theorem inWindow_start (start len : Nat) (h : 0 < len) : inWindow start len start = true := by
  sorry

/-- Moving the window and the time by the same number of ticks changes nothing. -/
theorem inWindow_shift (start len t k : Nat) :
    inWindow (start + k) len (t + k) = inWindow start len t := by
  sorry

/-- A tick before the window opens is not in it. -/
theorem before_not_inWindow (start len t : Nat) (h : t < start) :
    inWindow start len t = false := by
  sorry

/-- A longer window with the same start holds every tick the shorter one holds. -/
theorem inWindow_mono (start len len' t : Nat) (hl : len ≤ len')
    (h : inWindow start len t = true) : inWindow start len' t = true := by
  sorry

end WindowContract
