-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SubtypeVal
Lesson 41-04: a value of a subtype is a pair of a number and a proof. `x.val` returns the number.
What type does `fromConfig.val` have: `Port`, or `Nat`?
-/
namespace SubtypeVal

/-- A port number together with a proof that it fits in 16 bits. -/
def Port : Type := {p : Nat // p < 65536}

/-- Port 8080, with the bound checked by `decide`. -/
def fromConfig : Port := ⟨8080, by decide⟩

/-- info: fromConfig.val : Nat -/
#guard_msgs in
#check fromConfig.val

end SubtypeVal
