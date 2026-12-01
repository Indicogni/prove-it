-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ResiduePin
Protected evidence for Gate 10, Part C (and the twin's Part C): what `simp` leaves on each
question's goal, pinned with `#guard_msgs` on `trace_state`. Not a learner file. Check it with
`./prove check solutions/chapters/10-automation/gate/residue/ResiduePin.lean`.
-/
namespace ResiduePin

def countAbove (t : Nat) : List Nat → Nat
  | [] => 0
  | d :: ds => (if t < d then 1 else 0) + countAbove t ds

def countBelow (t : Nat) : List Nat → Nat
  | [] => 0
  | d :: ds => (if d < t then 1 else 0) + countBelow t ds

/-! Gate, Part C: choice b. -/

/--
trace: xs : List Nat
⊢ 1 + countAbove 100 xs = countAbove 100 xs + 1
-/
#guard_msgs in
example (xs : List Nat) : countAbove 100 (150 :: xs) = countAbove 100 xs + 1 := by
  simp [countAbove]
  trace_state
  omega

/-! Gate, Part C, choice d: what `simp only [countAbove]` leaves instead. -/

/--
trace: xs : List Nat
⊢ (if 100 < 150 then 1 else 0) + countAbove 100 xs = countAbove 100 xs + 1
-/
#guard_msgs in
example (xs : List Nat) : countAbove 100 (150 :: xs) = countAbove 100 xs + 1 := by
  simp only [countAbove]
  trace_state
  simp
  omega

/-! Twin, Part C: choice d. -/

-- The hypothesis `h : False` is there only so the example can close after the trace; `simp`
-- does not read hypotheses unless you pass them.
/--
trace: shelf : List Nat
h : False
⊢ False
-/
#guard_msgs in
example (shelf : List Nat) (h : False) : countBelow 10 (25 :: shelf) = countBelow 10 shelf + 1 := by
  simp [countBelow]
  trace_state
  exact h

end ResiduePin
