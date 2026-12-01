-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ListIdentities.Hidden
open ListIdentities

/-! Each identity applied to concrete lists, and both sides evaluated by compiled code with
`#guard`. The statement lock already gives the theorems at any instance; these checks add the
concrete reading. No locked theorem has a hypothesis, so there is no witness to supply. -/

/-- A1 at two short lists. -/
-- @lesson 07-02
theorem nil_mid_at : [1, 2] ++ [] ++ [3] = [1, 2] ++ [3] :=
  append_nil_mid [1, 2] [3]

-- @lesson 07-02
#guard [1, 2] ++ [] ++ [3] == [1, 2, 3]

/-- A2 at four lists, one of them empty. -/
-- @lesson 07-05
theorem regroup_at : [1] ++ ([2] ++ []) ++ [3, 4] = [1] ++ [2] ++ ([] ++ [3, 4]) :=
  regroup [1] [2] [] [3, 4]

-- @lesson 07-05
#guard [1] ++ ([2] ++ []) ++ [3, 4] == [1] ++ [2] ++ ([] ++ [3, 4])

/-- A3 at lists of different lengths. -/
-- @lesson 07-02
theorem length_comm_at : ([1, 2, 3] ++ [4]).length = ([4] ++ [1, 2, 3]).length :=
  length_comm [1, 2, 3] [4]

-- @lesson 07-02
#guard ([1, 2, 3] ++ [4]).length == 4

/-- B1 and B2 at concrete lists. -/
-- @lesson 07-05
theorem length_double_at : ([5, 6, 7] ++ [5, 6, 7]).length = 2 * [5, 6, 7].length :=
  length_double [5, 6, 7]

-- @lesson 07-05
theorem length_twice_at : ([1, 2] ++ [9] ++ [1, 2]).length = 2 * [1, 2].length + [9].length :=
  length_twice [1, 2] [9]

-- @lesson 07-05
#guard ([1, 2] ++ [9] ++ [1, 2]).length == 5

end ListIdentities.Hidden
