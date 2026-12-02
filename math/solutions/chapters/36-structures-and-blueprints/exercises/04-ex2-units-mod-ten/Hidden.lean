-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace UnitsModTen.Hidden
open UnitsModTen

/-- Your `totient_ten`, read back as the claim the README asks for. -/
-- @lesson 36-04
theorem totient_ten_check : Nat.totient 10 = 4 := by
  first
    | exact totient_ten.symm
    | exact totient_ten

end UnitsModTen.Hidden
