-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DvdMacro
Lesson 43-03: a tactic `dvd_close` for goals `d ∣ e`, declared with `syntax` and given five rules
with `macro_rules`, one of which calls `dvd_close` again. It is used on two sums. `#print` shows
the proof term each use built. Output pinned with `#guard_msgs`.
-/
namespace DvdMacro

/-- A tactic for goals of the form `d ∣ e`; the rules below give it its meaning. -/
syntax "dvd_close" : tactic

macro_rules
  | `(tactic| dvd_close) => `(tactic| decide)
macro_rules
  | `(tactic| dvd_close) => `(tactic| exact Nat.dvd_refl _)
macro_rules
  | `(tactic| dvd_close) => `(tactic| exact Nat.dvd_mul_right _ _)
macro_rules
  | `(tactic| dvd_close) => `(tactic| (rw [Nat.mul_comm]; exact Nat.dvd_mul_right _ _))
macro_rules
  | `(tactic| dvd_close) => `(tactic| (apply Nat.dvd_add <;> dvd_close))

/-- Each summand is a multiple of 3, written two ways. -/
theorem three_dvd (x y : Nat) : 3 ∣ 3 * x + y * 3 := by
  dvd_close -- @at d1

/-- Three summands, one of them a numeral. -/
theorem five_dvd (x : Nat) : 5 ∣ 5 * x + 10 + x * 5 := by
  dvd_close -- @at d2

/--
info: theorem DvdMacro.three_dvd : ∀ (x y : Nat), 3 ∣ 3 * x + y * 3 :=
fun x y =>
  Nat.dvd_add (Nat.dvd_mul_right 3 x)
    (Eq.mpr (id (congrArg (fun _a => 3 ∣ _a) (Nat.mul_comm y 3))) (Nat.dvd_mul_right 3 y))
-/
#guard_msgs in
#print three_dvd

end DvdMacro
