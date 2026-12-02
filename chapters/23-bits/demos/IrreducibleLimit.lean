-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IrreducibleLimit
Lesson 23-05: a definition its author marked `@[irreducible]`, which asks tactics not to unfold it.
`decide` evaluates in the elaborator, which respects that request. `decide +kernel` leaves the
evaluation to the kernel. Which one sees the value?
-/
namespace IrreducibleLimit

/-- The largest packet a service accepts, in bytes; marked so that tactics treat it as opaque. -/
@[irreducible] def maxPacket : UInt8 := 200

/--
error: Tactic `decide` failed to reduce
  @decide (maxPacket = 200) (instDecidableEqUInt8 maxPacket 200)
to `true` or `false`.

After unfolding the instances `instDecidableEqBitVec`, `instDecidableEqFin`, `instDecidableEqNat`, `instDecidableEqUInt8`, `BitVec.decEq`, `Nat.decEq`, and `UInt8.decEq`, reduction got stuck at
  (↑maxPacket.toBitVec.toFin).beq ↑(UInt8.toBitVec 200).toFin
-/
#guard_msgs in
theorem maxPacket_eq : maxPacket = 200 := by
  decide

theorem maxPacket_eq_kernel : maxPacket = 200 := by
  decide +kernel

end IrreducibleLimit
