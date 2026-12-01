-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Buckets.Hidden
open Buckets

/-- The (lo, hi) pairs every statement in the role of `midSpec` is decided on: empty and
one-point ranges, short and long ones, ranges that start at 0 and ranges written backwards. -/
def inputs : List (Nat × Nat) :=
  [(0, 0), (4, 4), (0, 1), (3, 4), (2, 6), (5, 9), (0, 10), (7, 20), (2, 0), (3, 1), (9, 5), (1, 2)]

-- @lesson 11-01
#guard chargeWithReserve 1000 700 200 == 300

-- @lesson 11-01
#guard chargeWithReserve 1000 850 200 == 1000

-- @lesson 11-01
#guard chargeWithReserve 5 7 0 == 5

-- @lesson 11-01
#guard chargeWithReserve 10 10 0 == 0

-- @lesson 11-01
#guard chargeWithReserve 10 4 6 == 6

/-- Witness: `charge_approved` applied to a bucket of 1000 tokens, a request of 700 and a reserve
of 200. -/
-- @lesson 11-01
theorem charge_approved_witness : chargeWithReserve 1000 700 200 + 700 = 1000 :=
  charge_approved 1000 700 200 (by decide)

/-- Witness: `charge_refused` applied to a bucket of 5 tokens and a request of 7, with no reserve. -/
-- @lesson 11-01
theorem charge_refused_witness : chargeWithReserve 5 7 0 = 5 :=
  charge_refused 5 7 0 (by decide)

end Buckets.Hidden
