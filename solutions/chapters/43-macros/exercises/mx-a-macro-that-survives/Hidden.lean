-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace LenClose.Hidden

-- @lesson 43-03
/-- `len_close` on two lists joined in either order. -/
theorem swap_halves (xs ys : List Nat) : (xs ++ ys).length = (ys ++ xs).length := by
  len_close

-- @lesson 43-03
/-- `len_close` on two values in front of a list. -/
theorem two_cons (a b : Nat) (xs : List Nat) : (a :: b :: xs).length = xs.length + 2 := by
  len_close

-- @lesson 43-03
/-- `len_close` with empty lists on both sides. -/
theorem nil_around (xs : List Nat) : ([] ++ xs ++ []).length = xs.length := by
  len_close

-- @lesson 43-03
/-- `len_close` with a hypothesis about a length. -/
theorem longer (xs ys : List Nat) (h : ys.length = xs.length + 2) :
    xs.length < (ys ++ [5]).length := by
  len_close

-- @lesson 42-01
/-- `pad_length` applies: its hypothesis can be met. -/
theorem pad_length_witness : (0 :: [7, 8, 9] ++ [0]).length = 5 :=
  pad_length [7, 8, 9] (by decide)

end LenClose.Hidden
