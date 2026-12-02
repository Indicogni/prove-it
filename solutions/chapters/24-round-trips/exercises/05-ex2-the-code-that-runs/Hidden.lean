-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FastFrame.Hidden
open FastFrame

/-- The byte strings every statement is decided on: empty input, an empty frame, a frame with
and without bytes after it, two short frames, a frame whose payload bytes differ, and a frame
followed by a second frame. -/
def inputs : List (List UInt8) :=
  [[], [0], [0, 4], [2, 7, 8], [2, 7, 8, 9], [5, 7, 8], [3, 1, 2], [3, 1, 2, 3, 2, 9, 9],
    [1, 9, 2, 7, 8]]

/-- The statement at full strength: on every byte string, not only on the sampled ones. A
statement that holds only for short byte strings still survives the samples and fails here.
Accepted shapes: the equation either way round, alone or as one conjunct of up to three, and a
function equation `dec = decodeFrame`. -/
-- @lesson 24-05
theorem agrees_full (dec : List UInt8 → Option (List UInt8 × List UInt8)) (h : Agrees dec)
    (bytes : List UInt8) : dec bytes = decodeFrame bytes := by
  first
  | exact h bytes
  | exact (h bytes).symm
  | exact (h bytes).1
  | exact (h bytes).1.symm
  | exact (h bytes).2
  | exact (h bytes).2.symm
  | exact (h bytes).2.1
  | exact (h bytes).2.1.symm
  | exact (h bytes).2.2
  | exact (h bytes).2.2.symm
  | exact congrFun h bytes
  | exact (congrFun h bytes).symm
  | fail "`Agrees dec` does not give `dec bytes = decodeFrame bytes` for every byte string"

end FastFrame.Hidden
