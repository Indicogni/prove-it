-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace EssentialsSums.Hidden
open EssentialsSums

-- @lesson 08-01
#guard geo 4 == 31

-- @lesson 08-01
#guard stepSum 3 == 22

-- @lesson 12-03
#guard oddSum 4 == 16

/-- The identities apply at a size no test above ran. -/
-- @lesson 08-01
theorem identities_at_ten : geo 10 + 1 = pow2 11 ∧ 2 * stepSum 10 = 11 * 32 ∧ oddSum 10 = 10 * 10 :=
  ⟨geo_closed 10, stepSum_closed 10, oddSum_closed 10⟩

/-- The divisibility lemma at a second odd number. -/
-- @lesson 12-02
theorem three_dvd_geo_seven : 3 ∣ geo 7 := three_dvd_geo 7 (by decide)

end EssentialsSums.Hidden
