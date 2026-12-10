-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The twin runs the learner file against `OddSumLib.v1` and
-- `OddSumLib.v2` (check 19); this fragment is appended to a copy of the learner file in each run,
-- so it never unfolds `oddSum` (sealed in version 2) and never applies `oddSum_succ` to an
-- argument (implicit in version 2). The witnesses apply each theorem with hypotheses where they
-- hold and the conclusion is not a closed computation the witness could do by itself.
namespace OddSumClient.Hidden
open OddSumLib OddSumClient

/-- Witness: three odd numbers sum to a positive number. -/
-- @lesson 42-04
theorem oddSum_pos_witness : 0 < oddSum 3 :=
  oddSum_pos 3 (by decide)

/-- Witness: 3 divides 6, so it divides the sum of the first six odd numbers. -/
-- @lesson 42-02
theorem dvd_oddSum_witness : 3 ∣ oddSum 6 :=
  dvd_oddSum 3 6 (by decide)

/-- The step fact at a concrete `n`, as a client uses it. -/
-- @lesson 42-02
theorem oddSum_step_at : oddSum 8 - oddSum 7 = 15 :=
  oddSum_step 7

/-- The two-step fact at a concrete `n`, as a client uses it. -/
-- @lesson 42-02
theorem oddSum_add_two_at : oddSum 5 = oddSum 3 + 16 :=
  oddSum_add_two 3

end OddSumClient.Hidden
