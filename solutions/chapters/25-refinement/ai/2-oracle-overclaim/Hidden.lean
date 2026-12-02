-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace OracleOverclaim.Hidden
open OracleOverclaim

/-- The key a request names, if any. -/
def keyOf : Req → Option String
  | .put k _ => some k
  | .del k => some k
  | .get k => some k
  | .compact => none

/-- Keys of the shape the assistant's generator writes: `k` followed by a request number. -/
def generatorKey (k : String) : Bool :=
  k.startsWith "k" && k.length ≥ 2 && (k.drop 1).all Char.isDigit

-- @lesson 25-05
#guard differs seq

-- @lesson 25-05
#guard seq.all (fun r => (keyOf r).all generatorKey)

end OracleOverclaim.Hidden
