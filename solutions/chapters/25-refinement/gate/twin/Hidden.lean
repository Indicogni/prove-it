-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace SortedSet.Hidden
open SortedSet

/-- The inserts every statement is decided on, as (set, inserted id, id asked about): the empty
set, inserts at the front, in the middle, at the end and of an id already there, each asked
about the inserted id and about others. -/
def inputs : List (SortedSet × Nat × Nat) :=
  [(⟨[]⟩, 5, 5),
   (⟨[]⟩, 5, 6),
   (⟨[10, 20, 30]⟩, 5, 5),
   (⟨[10, 20, 30]⟩, 5, 10),
   (⟨[10, 20, 30]⟩, 15, 15),
   (⟨[10, 20, 30]⟩, 15, 20),
   (⟨[10, 20, 30]⟩, 40, 40),
   (⟨[10, 20, 30]⟩, 40, 30),
   (⟨[10, 20, 30]⟩, 20, 20),
   (⟨[10, 20, 30]⟩, 20, 25),
   (⟨[7]⟩, 7, 7)]

-- @lesson 25-01
#guard SortedSet.view ⟨[10, 20, 30]⟩ 20

-- @lesson 25-01
#guard !SortedSet.view ⟨[10, 20, 30]⟩ 25

-- @lesson 25-02
#guard increasing [3, 8, 41]

-- @lesson 25-02
#guard !increasing [3, 8, 8]

-- @lesson 25-02
#guard !increasing [8, 3]

/-- Witness: `contains_eq_view` applied to a set whose list passes your check, so its hypothesis
can hold for a set that is not empty. -/
-- @lesson 25-02
theorem contains_witness :
    SortedSet.contains ⟨[3, 8, 41]⟩ 8 = SortedSet.view ⟨[3, 8, 41]⟩ 8 :=
  contains_eq_view ⟨[3, 8, 41]⟩ 8 (by decide)

end SortedSet.Hidden
