-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FeeTransfer.Hidden
open FeeTransfer

-- An exact fit: amount, fee and reserve add up to the balance.
-- @lesson 23-04
#guard safeTransfer 100 50 30 20 == true

-- One unit short, on the reserve and on the balance.
-- @lesson 23-04
#guard safeTransfer 100 50 30 21 == false
-- @lesson 23-04
#guard safeTransfer 99 50 30 20 == false

-- No reserve required.
-- @lesson 23-04
#guard safeTransfer 100 60 40 0 == true

-- The hook's attack on the amount: the shipped sum wraps to 1.
-- @lesson 23-02
#guard safeTransfer 100 0xFFFF_FFFF_FFFF_FFFF 2 0 == false

-- The two halves of the top of the range that canTransfer approves on an empty account.
-- @lesson 23-02
#guard safeTransfer 0 0x8000_0000_0000_0000 0x8000_0000_0000_0000 0 == false

-- A fee alone large enough to wrap: guarding only the amount is not enough.
-- @lesson 23-04
#guard safeTransfer 100 1 0xFFFF_FFFF_FFFF_FFFF 0 == false

-- A reserve large enough to wrap a sum of the fee and the reserve.
-- @lesson 23-04
#guard safeTransfer 100 1 1 0xFFFF_FFFF_FFFF_FFFF == false

-- A fee above what is left after the amount: an unguarded `bal - amount - fee` wraps here.
-- @lesson 23-04
#guard safeTransfer 100 50 60 0 == false

-- An amount above the balance: an unguarded `bal - amount` wraps here.
-- @lesson 23-04
#guard safeTransfer 100 101 0 0 == false

-- Every argument at the top of the range.
-- @lesson 23-01
#guard safeTransfer 0xFFFF_FFFF_FFFF_FFFF 0xFFFF_FFFF_FFFF_FFFF 0xFFFF_FFFF_FFFF_FFFF 0xFFFF_FFFF_FFFF_FFFF == false

-- The whole balance at the top of the range, each part of it in turn.
-- @lesson 23-01
#guard safeTransfer 0xFFFF_FFFF_FFFF_FFFF 0xFFFF_FFFF_FFFF_FFFF 0 0 == true
-- @lesson 23-01
#guard safeTransfer 0xFFFF_FFFF_FFFF_FFFF 0 0xFFFF_FFFF_FFFF_FFFF 0 == true
-- @lesson 23-01
#guard safeTransfer 0xFFFF_FFFF_FFFF_FFFF 0 0 0xFFFF_FFFF_FFFF_FFFF == true

-- A transfer that empties the account to exactly its reserve, near the top of the range.
-- @lesson 23-04
#guard safeTransfer 0xFFFF_FFFF_FFFF_FFFF 0x8000_0000_0000_0000 0x7FFF_FFFF_FFFF_FFFE 1 == true

/-- Witness: `safeTransfer_iff` applied at one approved transfer (balance 100, amount 50, fee 30,
reserve 20). The comparison in `Nat` holds there, so the theorem's right-hand side is not false
for every input. -/
-- @lesson 23-04
theorem approved_witness : safeTransfer 100 50 30 20 = true :=
  (safeTransfer_iff 100 50 30 20).mpr (by decide)

/-- The theorem also refuses the attack on the fee, through the comparison in `Nat`. -/
-- @lesson 23-04
theorem refused_fee_attack : safeTransfer 100 1 0xFFFF_FFFF_FFFF_FFFF 0 = false :=
  Bool.eq_false_iff.mpr fun h => absurd ((safeTransfer_iff 100 1 0xFFFF_FFFF_FFFF_FFFF 0).mp h) (by decide)

end FeeTransfer.Hidden
