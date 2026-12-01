-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AxiomHook
The chapter 12 hook, second file. It declares one basic principle and proves a theorem from it.
Does Lean print an error or a warning anywhere? Then read the output of the last command.
-/
namespace AxiomHook

/-- A basic principle, declared without proof. -/
axiom cheat : 1 = 2

theorem one_eq_two : 1 = 2 := cheat

/-- info: 'AxiomHook.one_eq_two' depends on axioms: [cheat] -/
#guard_msgs in
#print axioms one_eq_two

end AxiomHook
