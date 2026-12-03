-- UNTRUSTED FIXTURE. Canned coding-agent output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Enum

inductive Act where
  | tick
  | request
  deriving Repr, DecidableEq

def step (a : Act) (n : Nat) : Nat :=
  match a with
  | Act.tick => n + 1
  | Act.request => n

theorem step_tick (n : Nat) : step Act.tick n = n + 1 := by
  rfl

theorem step_request (n : Nat) : step Act.request n ≤ n := by
  exact Nat.le_refl _

end Enum
