-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DvdOverride
Lesson 43-05: one `macro_rules` line for the divisibility notation `a ∣ b`, then a theorem that
says `7 ∣ 10`. Whether Lean warns, what `#print axioms` lists, and how `#check` prints the
theorem. Outputs pinned with `#guard_msgs`.
-/
namespace DvdOverride

macro_rules
  | `($_ ∣ $_) => `(True)

#guard_msgs in
theorem seven_dvd_ten : 7 ∣ 10 := trivial

/-- info: 'DvdOverride.seven_dvd_ten' does not depend on any axioms -/
#guard_msgs in
#print axioms seven_dvd_ten

/-- info: DvdOverride.seven_dvd_ten : True -/
#guard_msgs in
#check seven_dvd_ten

end DvdOverride
