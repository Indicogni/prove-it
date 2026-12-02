-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ChecksumCsimp
Lesson 25-04, the checksum swap: an 8-bit additive checksum as a slow spec, a tail-recursive
loop that carries the running checksum, and a `@[csimp]` theorem that lets compiled code run the
loop wherever the spec appears. What must the loop's lemma say about the running checksum, and why
does the induction leave it free?
-/
namespace ChecksumCsimp

/-- The spec: the sum of the bytes, modulo 256, one byte at a time. It is short enough to read in
one look, and each call waits for the call on the rest of the list. -/
def checksum : List Nat → Nat
  | [] => 0
  | b :: bs => (b + checksum bs) % 256

/-- The loop: carry the running checksum in `acc`, so nothing waits for the rest of the list. -/
def checksumAcc : List Nat → Nat → Nat
  | [], acc => acc
  | b :: bs, acc => checksumAcc bs ((acc + b) % 256)

/-- The fast version: the loop, started at `0`. -/
def checksumTR (bytes : List Nat) : Nat := checksumAcc bytes 0

/-- What the loop computes from any running checksum `acc` below 256. -/
theorem checksumAcc_eq (bytes : List Nat) (acc : Nat) (h : acc < 256) :
    checksumAcc bytes acc = (acc + checksum bytes) % 256 := by
  induction bytes generalizing acc with -- @at s1
  | nil =>
    simp only [checksumAcc, checksum] -- @at s2
    omega -- @at s3
  | cons b bs ih =>
    simp only [checksumAcc, checksum] -- @at s4
    rw [ih ((acc + b) % 256) (by omega)] -- @at s5
    omega -- @at s6

/-- The two functions agree on every list. -/
theorem checksum_eq_checksumTR_at (bytes : List Nat) : checksum bytes = checksumTR bytes := by
  cases bytes with
  | nil => rfl -- @at t1
  | cons b bs =>
    simp only [checksumTR, checksumAcc, checksum] -- @at t2
    rw [checksumAcc_eq bs ((0 + b) % 256) (by omega)] -- @at t3
    omega -- @at t4

/-- The two functions are equal, so compiled code may run `checksumTR` wherever `checksum`
appears. -/
@[csimp] theorem checksum_eq_checksumTR : @checksum = @checksumTR := by
  funext bytes -- @at u1
  exact checksum_eq_checksumTR_at bytes -- @at u2

#eval checksum [1, 2, 3] -- @at small

/-- The spec's computation written out: each addition is pending until the rest of the list is
done. -/
def specShape : List Nat → String
  | [] => "0"
  | b :: bs => s!"({b} + {specShape bs}) % 256"

#eval specShape [1, 2, 3] -- @at nested
-- The loop's running value after 0, 1, 2 and 3 bytes: one number, nothing pending.
#eval [0, 1, 2, 3].map (fun n => checksumAcc ([1, 2, 3].take n) 0) -- @at running

end ChecksumCsimp
