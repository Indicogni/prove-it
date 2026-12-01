-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpShrink
Lesson 10-01. `simp?` on the retry log prints a `simp only` call with five lemmas
(`demos/SimpTrace.lean`). Pasted back as it is, the call still closes the goal, and Lean's
unused-argument check names one lemma the pasted call never used. `#guard_msgs` pins that
warning. The shrunk call, without the lemma, closes the goal with no warning.
-/
namespace SimpShrink

/--
warning: This simp argument is unused:
  Nat.add_left_cancel_iff

Hint: Omit it from the simp argument list.
  [apply] simp only [List.length_append, List.length_cons, List.length_nil, Nat.zero_add]

Note: This linter can be disabled with `set_option linter.unusedSimpArgs false`
-/
#guard_msgs in
example (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  simp only [List.length_append, List.length_cons, List.length_nil, Nat.zero_add, Nat.add_left_cancel_iff]

/-- The suggestion, shrunk by the lemma Lean named. -/
theorem log_length_shrunk (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  simp only [List.length_append, List.length_cons, List.length_nil, Nat.zero_add]

end SimpShrink
