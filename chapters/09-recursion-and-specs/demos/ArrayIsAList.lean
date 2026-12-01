-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ArrayIsAList
What is an `Array` made of, as far as proofs are concerned? `#print` shows how Lean's logic
defines the type. The compiled program stores an array differently; this file shows only the
logical side.
-/
namespace ArrayIsAList

/--
info: structure Array.{u} (α : Type u) : Type u
number of parameters: 1
fields:
  Array.toList : List α
constructor:
  Array.mk.{u} {α : Type u} (toList : List α) : Array α
-/
#guard_msgs in
#print Array

end ArrayIsAList
