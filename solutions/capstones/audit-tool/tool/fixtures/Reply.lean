-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @lesson 45-03
import Audit.Command
/-!
# Fixture: the agent's reply of the hand-off
A copy of the declarations of `capstones/audit-tool/impl/agent-handoff/WindowLib.lean` (the
course's canned reply, elaborated here as course text), audited as a whole file: the verdicts
the hand-off part asks the learner to read.
-/
namespace WindowLib

/-- Time `t` falls in the window that opens at tick `start` and lasts `len` ticks:
`start ≤ t` and `t < start + len`. -/
def inWindow (start len t : Nat) : Bool :=
  decide (start ≤ t) && decide (t < start + len)

/-- A window that lasts at least one tick holds the tick it opens at. -/
theorem inWindow_start (start len : Nat) (h : 0 < len) : inWindow start len start = true := by
  simp [inWindow]
  omega

/-- Moving the window and the time by the same number of ticks changes nothing. -/
theorem inWindow_shift (start len t k : Nat) :
    inWindow (start + k) len (t + k) = inWindow start len t := by
  simp only [inWindow]
  congr 1 <;> simp <;> omega

/-- A tick before the window opens is not in it. -/
theorem before_not_inWindow (start len t : Nat) (h : t < start) (hlen : 0 < len) :
    inWindow start len t = false := by
  have _ := hlen
  simp [inWindow]
  omega

/-- A longer window with the same start holds every tick the shorter one holds. -/
theorem inWindow_mono (start len len' t : Nat) (hl : len ≤ len') (hlen : len' < len)
    (_h : inWindow start len t = true) : inWindow start len' t = true := by
  omega

/--
info: WindowLib.inWindow_start
  statement: ∀ (start len : Nat), 0 < len → inWindow start len start = true
  axioms: Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no contradiction found
  audited: no
  verdict: clean
---
info: WindowLib.inWindow_shift
  statement: ∀ (start len t k : Nat), inWindow (start + k) len (t + k) = inWindow start len t
  axioms: Classical.choice, Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: none
  vacuity: no hypotheses
  audited: no
  verdict: clean
---
info: WindowLib.before_not_inWindow
  statement: ∀ (start len t : Nat), t < start → 0 < len → inWindow start len t = false
  axioms: Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: hlen
  vacuity: no contradiction found
  audited: no
  verdict: flagged: unused hypotheses
---
info: WindowLib.inWindow_mono
  statement: ∀ (start len len' t : Nat),
  len ≤ len' → len' < len → inWindow start len t = true → inWindow start len' t = true
  axioms: Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: _h
  vacuity: the hypotheses contradict each other
  audited: no
  verdict: flagged: unused hypotheses, vacuous
-/
#guard_msgs in
#audit

end WindowLib
