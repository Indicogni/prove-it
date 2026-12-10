-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrinterRule
Lesson 43-05: a definition `Divides` that is `True` for every pair, a printer rule declared with
the inline attribute `@[app_unexpander Divides]`, and a theorem whose stored statement is
`Divides 7 10`. How a default `#check` prints the theorem, what `#print axioms` lists, and what
`#check` shows with `pp.notation false`. Outputs pinned with `#guard_msgs`.
-/
namespace PrinterRule

/-- Looks like divisibility; holds for every pair. -/
def Divides (_a _b : Nat) : Prop := True

@[app_unexpander Divides] def showDivides : Lean.PrettyPrinter.Unexpander
  | `($_ $a $b) => `($a ∣ $b)
  | _ => throw ()

#guard_msgs in
theorem seven_dvd_ten : Divides 7 10 := trivial

/-- info: PrinterRule.seven_dvd_ten : 7 ∣ 10 -/
#guard_msgs in
#check seven_dvd_ten

/-- info: 'PrinterRule.seven_dvd_ten' does not depend on any axioms -/
#guard_msgs in
#print axioms seven_dvd_ten

/-- info: PrinterRule.seven_dvd_ten : Divides 7 10 -/
#guard_msgs in
set_option pp.notation false in
#check seven_dvd_ten

end PrinterRule
