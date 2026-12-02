-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace QuoteCache.Hidden
open QuoteCache

/-- The quotes every statement is decided on: valid memos with 0 to 4 pairs, asked for a stored
weight (a hit) or a new one (a miss), including a full memo, where a miss evicts the oldest pair,
weights on each side of the 500 g and 2 kg price steps, and misses one gram below a price step
(599 g, 1999 g). -/
def inputs : List (Memo × Nat) :=
  [(⟨[]⟩, 300),
   (⟨[]⟩, 2600),
   (⟨[(500, 5)]⟩, 500),
   (⟨[(500, 5)]⟩, 501),
   (⟨[(700, 7)]⟩, 599),
   (⟨[(700, 7), (2000, 20)]⟩, 2000),
   (⟨[(700, 7), (2000, 20)]⟩, 1999),
   (⟨[(700, 7), (2000, 20), (300, 5)]⟩, 300),
   (⟨[(2100, 22), (700, 7), (2000, 20), (300, 5)]⟩, 300),
   (⟨[(2100, 22), (700, 7), (2000, 20), (300, 5)]⟩, 2100),
   (⟨[(2100, 22), (700, 7), (2000, 20), (300, 5)]⟩, 900),
   (⟨[(2100, 22), (700, 7), (2000, 20), (300, 5)]⟩, 2101)]

-- @lesson 25-01
#guard Memo.view ⟨[(500, 5), (800, 8)]⟩ 800 == some 8

-- @lesson 25-01
#guard Memo.view ⟨[(500, 5), (800, 8)]⟩ 600 == none

-- @lesson 25-01
#guard Memo.view ⟨[(500, 5), (500, 9)]⟩ 500 == some 5

-- @lesson 25-02
#guard pricesOk [(2100, 22), (700, 7), (300, 5)]

-- @lesson 25-02
#guard !pricesOk [(700, 7), (300, 6)]

/-- Witness: the hypothesis of every quote in `spec_ref` can hold for a memo that is not empty:
three right prices pass your check. -/
-- @lesson 25-02
theorem inv_witness : Memo.Inv ⟨[(2100, 22), (700, 7), (300, 5)]⟩ := by
  decide

end QuoteCache.Hidden
