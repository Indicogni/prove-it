-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LocalBaseline
Two search tools that ship with Lean, on a goal from the scoreboard and one about divisibility.
They run on your machine and need no network and no account. Does each one close its goal, and
what does it print? `demos/GrindAlone.lean` tries `grind` on its own on the first goal.
-/
namespace LocalBaseline

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/--
info: Try these:
  [apply] (fun_induction total) <;> grind
  [apply] (fun_induction total) <;> grind only [← List.not_mem_nil, = List.mem_cons, #7093]
  [apply] (fun_induction total) <;> grind only [← List.not_mem_nil, = List.mem_cons]
  [apply] ·
    fun_induction total
    · grind => instantiate only [← List.not_mem_nil]
    ·
      grind =>
        instantiate only [= List.mem_cons]
        cases #7093 <;> lia
-/
#guard_msgs in
/-- Every score is at most the total: `try?` searches over combinations of tactics. -/
theorem le_total (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ total xs := by
  try?

/-- info: Try this:
  [apply] exact Nat.dvd_gcd ha hb -/
#guard_msgs in
/-- A common divisor of `a` and `b` divides their gcd: `exact?` searches the library. -/
theorem dvd_gcd_of_dvd (a b d : Nat) (ha : d ∣ a) (hb : d ∣ b) : d ∣ Nat.gcd a b := by
  exact?

end LocalBaseline
