-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FloatEquality
A latency metric is a `Float`, and `0.0 / 0.0` is the "not a number" value NaN. `Float` has both
a `==` and a decidable `=`. Do they agree on NaN? On `0.0` and `-0.0`? And can a theorem say what
`==` gives on NaN?
-/
namespace FloatEquality

def nan : Float := 0.0 / 0.0

/-- info: false -/
#guard_msgs in
#eval nan == nan

/-- info: true -/
#guard_msgs in
#eval decide (nan = nan)

/-- info: true -/
#guard_msgs in
#eval (0.0 : Float) == (-0.0 : Float)

/-- info: false -/
#guard_msgs in
#eval decide ((0.0 : Float) = (-0.0 : Float))

/--
info: structure Float : Type
number of parameters: 0
fields:
  Float.toModel : Float.Model
constructor:
  Float.ofModel (toModel : Float.Model) : Float
-/
#guard_msgs in
#print Float

/-- The NaN comparison as a theorem, checked by `decide`. Which axioms does it rest on? -/
theorem nan_ne : ((0.0 / 0.0 : Float) == (0.0 / 0.0 : Float)) = false := by decide

/-- info: 'FloatEquality.nan_ne' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms nan_ne

end FloatEquality
