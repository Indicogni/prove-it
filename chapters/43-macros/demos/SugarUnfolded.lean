-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SugarUnfolded
Lesson 43-01: four statements and one definition written with notation you have used since the
spine, each printed twice by `#check` or `#print`: as Lean shows it by default, and with the
option `pp.notation` turned off, which prints the term underneath the notation. Outputs pinned
with `#guard_msgs`.
-/
namespace SugarUnfolded

/-- The clamp of chapter 00: below `lo` gives `lo`, above `hi` gives `hi`, otherwise `x`. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

/-- info: ∀ (n : Nat), n > 0 → n ≠ 3 : Prop -/
#guard_msgs in
#check ∀ n > 0, n ≠ 3

/-- info: ∀ (n : Nat), GT.gt n 0 → Ne n 3 : Prop -/
#guard_msgs in
set_option pp.notation false in
#check ∀ n > 0, n ≠ 3

/-- info: 3 ∣ 12 : Prop -/
#guard_msgs in
#check 3 ∣ 12

/-- info: Dvd.dvd 3 12 : Prop -/
#guard_msgs in
set_option pp.notation false in
#check 3 ∣ 12

/-- info: ¬3 ∣ 13 : Prop -/
#guard_msgs in
#check ¬ 3 ∣ 13

/-- info: Not (Dvd.dvd 3 13) : Prop -/
#guard_msgs in
set_option pp.notation false in
#check ¬ 3 ∣ 13

/-- info: 2 + 3 * 4 : Nat -/
#guard_msgs in
#check 2 + 3 * 4

/-- info: HAdd.hAdd 2 (HMul.hMul 3 4) : Nat -/
#guard_msgs in
set_option pp.notation false in
#check 2 + 3 * 4

/--
info: def SugarUnfolded.clamp : Int → Int → Int → Int :=
fun lo hi x => if x < lo then lo else if hi < x then hi else x
-/
#guard_msgs in
#print clamp

/--
info: def SugarUnfolded.clamp : Int → Int → Int → Int :=
fun lo hi x => ite (LT.lt x lo) lo (ite (LT.lt hi x) hi x)
-/
#guard_msgs in
set_option pp.notation false in
#print clamp

end SugarUnfolded
