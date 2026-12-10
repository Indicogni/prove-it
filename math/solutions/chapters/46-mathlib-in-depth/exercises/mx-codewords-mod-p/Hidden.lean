-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CodewordsModP.Hidden
open CodewordsModP

/-- The instance hypothesis can hold: modulo 2, the count gives 2 ^ 2 accepted words. -/
-- @lesson 46-01
theorem card_ker_sum3_two : Nat.card (LinearMap.ker (sum3 2)) = 2 ^ 2 :=
  card_ker_sum3 2

/-- The same modulo 3, so the statement is used at a second prime. -/
-- @lesson 46-01
theorem finrank_ker_sum3_three : Module.finrank (ZMod 3) (LinearMap.ker (sum3 3)) = 2 :=
  finrank_ker_sum3 3

end CodewordsModP.Hidden
