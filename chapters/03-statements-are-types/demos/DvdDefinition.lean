-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DvdDefinition
Lesson 03-04, for the paper proof. What does Lean mean by `a ∣ b` on `Nat`? `#print` shows the
definition behind the symbol.
-/
namespace DvdDefinition

/--
info: @[instance_reducible] def Nat.instDvd : Dvd Nat :=
{ dvd := fun a b => ∃ c, b = a * c }
-/
#guard_msgs in
#print Nat.instDvd

end DvdDefinition
