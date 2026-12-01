-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Ledger.Hidden
open Ledger

-- @lesson 08-04
#guard totalFast [3, 4, 5] == 12

/-- `totalAcc_eq` at a starting sum that is not zero: the statement covers every `acc`. -/
-- @lesson 08-04
theorem acc_ten : totalAcc [1, 2] 10 = total [1, 2] + 10 :=
  totalAcc_eq [1, 2] 10

/-- `totalFast_eq` at a concrete ledger. -/
-- @lesson 08-04
theorem fast_ledger : totalFast [3, 4, 5] = total [3, 4, 5] :=
  totalFast_eq [3, 4, 5]

/-- A shelf of four bins holding 4, 2, 0 and 7 units. -/
def s0 : Shelf :=
  Shelf.bin 4 (Shelf.bin 2 Shelf.empty Shelf.empty)
    (Shelf.bin 0 Shelf.empty (Shelf.bin 7 Shelf.empty Shelf.empty))

/-- `stock_restock` at the concrete shelf `s0`. -/
-- @lesson 08-02
theorem restock_s0 : stock (restock s0) = stock s0 + bins s0 :=
  stock_restock s0

-- @lesson 08-02
#guard stock (restock s0) == 17 && stock s0 == 13 && bins s0 == 4

end Ledger.Hidden
