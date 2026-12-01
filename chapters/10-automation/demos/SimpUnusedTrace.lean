-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpUnusedTrace
Lesson 10-01. `simp?` suggested `Nat.add_left_cancel_iff` for the retry log, and the pasted call
then reported it unused. A trace option prints every rewrite `simp` makes, in order; the two runs
below are pinned. Which rewrite closes the goal in each run?
-/
namespace SimpUnusedTrace

/--
trace: [Meta.Tactic.simp.rewrite] List.length_append:1000:
      (log ++ [e]).length
    ==>
      log.length + [e].length
[Meta.Tactic.simp.rewrite] List.length_cons:1000:
      [e].length
    ==>
      [].length + 1
[Meta.Tactic.simp.rewrite] List.length_nil:1000:
      [].length
    ==>
      0
[Meta.Tactic.simp.rewrite] Nat.zero_add:1000:
      0 + 1
    ==>
      1
[Meta.Tactic.simp.rewrite] Nat.add_left_cancel_iff:10000:
      log.length + 1 = log.length + 1
    ==>
      1 = 1
[Meta.Tactic.simp.rewrite] eq_self:1000:
      1 = 1
    ==>
      True
-/
#guard_msgs in
set_option trace.Meta.Tactic.simp.rewrite true in
example (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  simp

/--
trace: [Meta.Tactic.simp.rewrite] List.length_append:1000:
      (log ++ [e]).length
    ==>
      log.length + [e].length
[Meta.Tactic.simp.rewrite] List.length_cons:1000:
      [e].length
    ==>
      [].length + 1
[Meta.Tactic.simp.rewrite] List.length_nil:1000:
      [].length
    ==>
      0
[Meta.Tactic.simp.rewrite] Nat.zero_add:1000:
      0 + 1
    ==>
      1
[Meta.Tactic.simp.rewrite] eq_self:1000:
      log.length + 1 = log.length + 1
    ==>
      True
-/
#guard_msgs in
set_option linter.unusedSimpArgs false in
set_option trace.Meta.Tactic.simp.rewrite true in
example (log : List Nat) (e : Nat) : (log ++ [e]).length = log.length + 1 := by
  simp only [List.length_append, List.length_cons, List.length_nil, Nat.zero_add, Nat.add_left_cancel_iff]

end SimpUnusedTrace
