-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
Gate 45 twin, package 1: the contract handed to the agent. A contract is a Lean file of
definitions and statements with `sorry` in place of every proof. This is course text: it is what
was agreed.

A thermostat moves the room temperature one degree a minute toward the goal `g`. `step g t` is the
temperature a minute after `t`, and `run g t k` the temperature after `k` minutes. The agent
proves the three theorems.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace ThermostatContract

/-- One minute of the thermostat: one degree toward the goal `g`, or no change at the goal. -/
def step (g t : Nat) : Nat := if t < g then t + 1 else if g < t then t - 1 else t

/-- The temperature after `k` minutes, starting from `t`. -/
def run (g t : Nat) : Nat → Nat
  | 0 => t
  | k + 1 => run g (step g t) k

/-- At the goal, a minute changes nothing. -/
theorem step_goal (g : Nat) : step g g = g := sorry

/-- Heating: from at most the goal, with at least as many minutes as degrees to climb, the room
reaches the goal. -/
theorem run_heats (g t k : Nat) (ht : t ≤ g) (hk : g ≤ t + k) : run g t k = g := sorry

/-- Witness: from 17 degrees, with the goal at 20, five minutes are enough. -/
theorem run_witness : run 20 17 5 = 20 := sorry

end ThermostatContract
