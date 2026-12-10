-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# SealedKernel
Lesson 42-02, read only: `@[irreducible]` is a hint to the elaborator, the part of Lean that runs
tactics. Does the kernel, which checks the finished proof, respect it? And does a tactic that asks
for every definition to be unfolded?
-/
namespace SealedKernel

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

/-- Units left before the limit, sealed. -/
@[irreducible] def Quota.remaining (q : Quota) : Nat := q.limit - q.used

-- The kernel evaluates the claim itself and reads the body: no message.
#guard_msgs in
example : (Quota.mk 2 5).remaining = 3 := by
  decide +kernel

-- `rfl` with every definition unfoldable, seals included: no message.
#guard_msgs in
example : (Quota.mk 2 5).remaining = 3 := by
  with_unfolding_all rfl

end SealedKernel
