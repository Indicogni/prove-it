-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DvdClose
Core (math) for lesson 43-03: a tactic `dvd_close` for goals `d ∣ e` on `Nat`, where `e` is a sum
of terms that `d` visibly divides. The three theorems below are proved by your tactic alone; the
course's hidden checks use it on sums you have not seen.
-/
namespace DvdClose

-- >>> GAP s1 (core): the tactic `dvd_close`, declared with `syntax` and given its rules with `macro_rules`.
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
  | `(tactic| dvd_close) => `(tactic| (apply Nat.dvd_trans _ (Nat.dvd_mul_right _ _); decide))
macro_rules
  | `(tactic| dvd_close) => `(tactic| (apply Nat.dvd_add <;> dvd_close))
-- <<< GAP s1

/-- Each summand is a multiple of 3, written two ways. -/
theorem three_dvd (x y : Nat) : 3 ∣ 3 * x + y * 3 := by
  -- >>> GAP g1 (core): one step, your tactic.
  dvd_close
  -- <<< GAP g1

/-- A numeral, a multiple and the divisor itself. -/
theorem seven_dvd (a : Nat) : 7 ∣ 14 + a * 7 + 7 := by
  -- >>> GAP g2 (core): one step, your tactic.
  dvd_close
  -- <<< GAP g2

/-- `6 * a` is a multiple of 3, because 3 divides 6. -/
theorem three_dvd_six_mul (a b : Nat) : 3 ∣ 6 * a + 3 * b := by
  -- >>> GAP g3 (core): one step, your tactic.
  dvd_close
  -- <<< GAP g3

end DvdClose
