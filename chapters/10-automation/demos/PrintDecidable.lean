-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintDecidable
Lesson 10-02. What a `Decidable` instance is on this version of Lean: a `Bool` together with
the evidence that the `Bool` tells the truth about the proposition. `#synth` finds the
instance Lean uses for one closed question, and `#eval` runs it.
-/
namespace PrintDecidable

/--
info: class Decidable (p : Prop) : Type
number of parameters: 1
fields:
  Decidable.decide : Bool
  Decidable.reflects_decide : (decide p).Reflects p
constructor:
  Decidable.intro {p : Prop} (decide : Bool) (reflects_decide : decide.Reflects p) : Decidable p
-/
#guard_msgs in
#print Decidable

/-- info: Nat.decidable_dvd 3 12 -/
#guard_msgs in
#synth Decidable (3 ∣ 12)

/-- info: true -/
#guard_msgs in
#eval decide (3 ∣ 12)

/-- info: false -/
#guard_msgs in
#eval decide (5 ∣ 12)

end PrintDecidable
