-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhereTheWorkWent
Lesson 42-01: `set_option diagnostics true` makes Lean count what it did while it checked one
proof: which `simp` lemmas fired, which definitions it unfolded, how often. Only counts at or
above the threshold (here 20) are printed. Two proofs of one closed goal about triangular
numbers, then the first proof again at twice the input: which counters grow with the input,
which of them names a definition of this file, and why does the second proof print nothing?
-/
namespace WhereTheWorkWent

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

/-- Gauss's formula, doubled so that no division appears. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [tri, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

/--
trace: [simp] Diagnostics
  [simp] used theorems (max: 58, num: 2):
    [simp] Nat.reduceAdd (builtin simproc) ↦ 58
    [simp] tri ↦ 31
  use `set_option diagnostics.threshold <num>` to control threshold for reporting counters
---
trace: [diag] Diagnostics
  [reduction] unfolded declarations (max: 31, num: 2):
    [reduction] Nat.rec ↦ 31
    [reduction] tri ↦ 31
  [reduction] unfolded reducible declarations (max: 31, num: 1):
    [reduction] Nat.casesOn ↦ 31
  [kernel] unfolded declarations (max: 179, num: 11):
    [kernel] Add.add ↦ 179
    [kernel] HAdd.hAdd ↦ 179
    [kernel] Nat.rec ↦ 120
    [kernel] Nat.casesOn ↦ 89
    [kernel] tri._f ↦ 89
    [kernel] tri.match_1 ↦ 89
    [kernel] OfNat.ofNat ↦ 83
    [kernel] Nat.brecOn ↦ 59
    [kernel] tri ↦ 59
    [kernel] instOfNatNat ↦ 54
    [kernel] Nat.brecOn.go ↦ 30
  use `set_option diagnostics.threshold <num>` to control threshold for reporting counters
-/
#guard_msgs in
set_option diagnostics true in
set_option diagnostics.threshold 20 in
theorem tri_30 : tri 30 = 465 := by
  simp [tri]

#guard_msgs in
set_option diagnostics true in
set_option diagnostics.threshold 20 in
/-- The same goal from the formula, used once: `30 * (30 + 1)` and `2 * 465` are the same number. -/
theorem tri_30' : tri 30 = 465 :=
  Nat.eq_of_mul_eq_mul_left (by decide) (two_mul_tri 30)

/--
trace: [simp] Diagnostics
  [simp] used theorems (max: 118, num: 2):
    [simp] Nat.reduceAdd (builtin simproc) ↦ 118
    [simp] tri ↦ 61
  use `set_option diagnostics.threshold <num>` to control threshold for reporting counters
---
trace: [diag] Diagnostics
  [reduction] unfolded declarations (max: 61, num: 2):
    [reduction] Nat.rec ↦ 61
    [reduction] tri ↦ 61
  [reduction] unfolded reducible declarations (max: 61, num: 1):
    [reduction] Nat.casesOn ↦ 61
  [kernel] unfolded declarations (max: 359, num: 11):
    [kernel] Add.add ↦ 359
    [kernel] HAdd.hAdd ↦ 359
    [kernel] Nat.rec ↦ 240
    [kernel] Nat.casesOn ↦ 179
    [kernel] tri._f ↦ 179
    [kernel] tri.match_1 ↦ 179
    [kernel] OfNat.ofNat ↦ 170
    [kernel] Nat.brecOn ↦ 119
    [kernel] tri ↦ 119
    [kernel] instOfNatNat ↦ 111
    [kernel] Nat.brecOn.go ↦ 60
  use `set_option diagnostics.threshold <num>` to control threshold for reporting counters
-/
#guard_msgs in
set_option diagnostics true in
set_option diagnostics.threshold 20 in
/-- The first proof again, at twice the input. -/
theorem tri_60 : tri 60 = 1830 := by
  simp [tri]

end WhereTheWorkWent
