-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace TakeSound.Hidden
open TakeSound

/-- The (count, bytes) pairs every statement is decided on: nothing from nothing, two bytes from
three, five from two (too few), all three of three, and one from nothing (too few). -/
def inputs : List (Nat × List UInt8) :=
  [(0, []), (2, [7, 8, 9]), (5, [7, 8]), (3, [1, 2, 3]), (1, [])]

/-- The statement at full strength: for every count and every byte string, not only for the
sampled pairs. A statement that caps the count or the input still survives the sampled pairs and
fails here. Accepted shapes: `A ∧ B` (the length of the chunk, and the chunk followed by the rest),
in either order, with each equation either way round, with extra conjuncts, and with the length
written as any facts `omega` combines into the equation. -/
-- @lesson 24-03
theorem sound_full (take : Nat → List UInt8 → Option (List UInt8 × List UInt8)) (h : Sound take)
    (n : Nat) (bytes : List UInt8) (r : List UInt8 × List UInt8) (hr : take n bytes = some r) :
    r.1.length = n ∧ r.1 ++ r.2 = bytes := by
  first
  | (have hh := h (n, bytes) r hr
     try dsimp only at hh
     refine ⟨?_, ?_⟩
     · first
       | omega
       | exact hh
       | exact hh.symm
       | exact hh.1
       | exact hh.1.symm
       | exact hh.2
       | exact hh.2.symm
       | exact hh.2.1
       | exact hh.2.1.symm
       | exact hh.2.2
       | exact hh.2.2.symm
     · first
       | exact hh
       | exact hh.symm
       | exact hh.1
       | exact hh.1.symm
       | exact hh.2
       | exact hh.2.symm
       | exact hh.2.1
       | exact hh.2.1.symm
       | exact hh.2.2
       | exact hh.2.2.symm)
  | fail "`Sound take` does not give `r.1.length = n` and `r.1 ++ r.2 = bytes` for every count `n`, every byte string `bytes` and every answer `r`"

end TakeSound.Hidden
