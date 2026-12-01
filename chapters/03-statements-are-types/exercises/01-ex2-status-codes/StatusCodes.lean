-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StatusCodes
Core exercise for lesson 03-01, code variant. An HTTP client sorts response codes with a `Bool`
check. Three claims about fixed values about status codes: an equation about the check, a comparison of two
numbers, and a comparison that is false, shown false through its `Bool` form. Read each statement
aloud before you prove it.
-/
namespace StatusCodes

/-- `isSuccess code` is `true` for the HTTP success codes, 200 to 299. -/
def isSuccess (code : Nat) : Bool := code / 100 == 2

/-- 201 Created is a success code. -/
theorem created_ok : isSuccess 201 = true := by
  -- >>> GAP g1 (core): the check computes to true at 201; prove the equation in one step.
  sorry -- GAP
  -- <<< GAP g1

/-- 404 Not Found is below 500, where the server-error codes begin. -/
theorem not_found_below_500 : 404 < 500 := by
  -- >>> GAP g2 (core): a comparison of two numbers, not an equation; prove it in one step.
  sorry -- GAP
  -- <<< GAP g2

/-- The claim "404 is below 400, where the client-error codes begin" is false: its decision
procedure returns `false`. -/
theorem not_found_not_below_400 : decide (404 < 400) = false := by
  -- >>> GAP g3 (core): show the claim false through its Bool form, in one step.
  sorry -- GAP
  -- <<< GAP g3

end StatusCodes
