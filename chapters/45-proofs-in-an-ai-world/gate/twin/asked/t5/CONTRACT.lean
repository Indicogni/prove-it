-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
Gate 45 twin, package 5: the contract handed to the agent. A contract is a Lean file of
definitions and statements with `sorry` in place of the bodies the agent writes and of every
proof. This is course text: it is what was agreed.

A car park has `cap` bays. `fits cap cars` says that `cars` cars fit in it. When a car arrives,
`admit cap cars` is the number of cars inside afterwards. The agent writes `admit` and proves the
three theorems. `fits` is supplied: it is part of what was agreed.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace CarParkContract

/-- `cars` cars fit in a car park with `cap` bays. -/
def fits (cap cars : Nat) : Prop := cars ≤ cap

/-- The number of cars inside after one more car arrives at the gate. -/
def admit (cap cars : Nat) : Nat := sorry

/-- The gate never lets the car park overflow. -/
theorem admit_fits (cap cars : Nat) (h : fits cap cars) : fits cap (admit cap cars) := sorry

/-- While a bay is free, the arriving car gets in. -/
theorem admit_grows (cap cars : Nat) (h : cars < cap) : admit cap cars = cars + 1 := sorry

/-- Witness: with 3 bays and 2 cars inside, the next car gets in. -/
theorem admit_witness : admit 3 2 = 3 := sorry

end CarParkContract
