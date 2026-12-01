-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DaggerTyped
Lesson 11-06: the induction of `DaggerNames`, where a later line copies the name the Infoview
shows for the hypothesis, dagger and all. Does Lean accept `a✝` as a name?
-/
namespace DaggerTyped

/-- The `n`-th ticket a machine prints: it starts at 0 and adds 2 each time. -/
def ticket : Nat → Nat
  | 0 => 0
  | n + 1 => ticket n + 2

theorem ticket_even (n : Nat) : ticket n % 2 = 0 := by
  induction n
  · rfl
  · have h := a✝
    omega

end DaggerTyped
