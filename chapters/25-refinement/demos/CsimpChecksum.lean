-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CsimpChecksum
Lesson 25-04: the same checksum spec, and a tail-recursive version with an accumulator. This
time the fast version is attached by a theorem tagged `@[csimp]`. What must that theorem say,
and what does Lean say when it says less?
-/
namespace CsimpChecksum

/-- The spec: the sum of the bytes, modulo 256, one byte at a time. -/
def checksum : List Nat → Nat
  | [] => 0
  | b :: bs => (b + checksum bs) % 256

/-- The loop: carry the running checksum in `acc`. -/
def checksumAcc : List Nat → Nat → Nat
  | [], acc => acc
  | b :: bs, acc => checksumAcc bs ((acc + b) % 256)

/-- The fast version: the loop, started at `0`. -/
def checksumTR (bytes : List Nat) : Nat := checksumAcc bytes 0

theorem checksumAcc_eq (bytes : List Nat) (acc : Nat) (h : acc < 256) :
    checksumAcc bytes acc = (acc + checksum bytes) % 256 := by
  induction bytes generalizing acc with
  | nil =>
    simp only [checksumAcc, checksum]
    omega
  | cons b bs ih =>
    simp only [checksumAcc, checksum]
    rw [ih ((acc + b) % 256) (by omega)]
    omega

/-- The same fact, one input at a time. -/
theorem checksum_eq_checksumTR_at (bytes : List Nat) : checksum bytes = checksumTR bytes := by
  cases bytes with
  | nil => rfl
  | cons b bs =>
    simp only [checksumTR, checksumAcc, checksum]
    rw [checksumAcc_eq bs ((0 + b) % 256) (by omega)]
    omega

/--
error: invalid 'csimp' theorem, only constant replacement theorems (e.g., `@f = @g`) are currently supported.
-/
#guard_msgs in
attribute [csimp] checksum_eq_checksumTR_at

/-- The two functions are equal; compiled code may run `checksumTR` wherever `checksum` appears. -/
@[csimp] theorem checksum_eq_checksumTR : @checksum = @checksumTR := by
  funext bytes
  exact checksum_eq_checksumTR_at bytes

/-- info: 6 -/
#guard_msgs in
#eval checksum [1, 2, 3]

/-- info: List.length_eq_lengthTR : @List.length = @List.lengthTR -/
#guard_msgs in
#check @List.length_eq_lengthTR

/-- info: List.map_eq_mapTR : @List.map = @List.mapTR -/
#guard_msgs in
#check @List.map_eq_mapTR

end CsimpChecksum
