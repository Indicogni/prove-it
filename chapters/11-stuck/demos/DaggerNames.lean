-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DaggerNames
Lesson 11-06: an induction written without naming the new variable and hypothesis. What names
does Lean give them, and can a later line refer to those names? `trace_state` prints the state
into Lean's messages, so it is pinned below.
-/
namespace DaggerNames

/-- The `n`-th ticket a machine prints: it starts at 0 and adds 2 each time. -/
def ticket : Nat → Nat
  | 0 => 0
  | n + 1 => ticket n + 2

/--
trace: case succ
n✝ : Nat
a✝ : ticket n✝ % 2 = 0
⊢ ticket (n✝ + 1) % 2 = 0
-/
#guard_msgs in
theorem ticket_even (n : Nat) : ticket n % 2 = 0 := by
  induction n
  · rfl
  · trace_state -- @at d1
    rename_i k ih -- @at d2
    show (ticket k + 2) % 2 = 0 -- @at d3
    omega

/--
trace: case succ
k : Nat
ih : ticket k % 2 = 0
⊢ ticket (k + 1) % 2 = 0
-/
#guard_msgs in
theorem ticket_even' (n : Nat) : ticket n % 2 = 0 := by
  induction n
  · rfl
  · rename_i k ih -- @at e1
    trace_state -- @at e2
    show (ticket k + 2) % 2 = 0
    omega

end DaggerNames
