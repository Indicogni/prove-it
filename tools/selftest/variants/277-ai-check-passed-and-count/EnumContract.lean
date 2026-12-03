-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EnumContract
Selftest contract for `./prove ai-check --against` over an enumeration: Lean generates
`Act.ctorIdx`, `Act.ofNat_ctorIdx` and `noConfusion` for `Act`, which the contract's author never
wrote. One definition to write and two statements to prove.
-/
namespace EnumContract

inductive Act where
  | tick
  | request
  deriving Repr, DecidableEq

/-- The count after one action. The implementer writes the body. -/
def step (a : Act) (n : Nat) : Nat := sorry

theorem step_tick (n : Nat) : step Act.tick n = n + 1 := sorry

theorem step_request (n : Nat) : step Act.request n = n := sorry

end EnumContract
