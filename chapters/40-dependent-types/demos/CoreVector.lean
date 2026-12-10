-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CoreVector
Lesson 40-05. Lean's own library has a vector type with its length in the type, `Vector α n`. It
is not the chapter's `Vec`. Read its definition: is the length an index computed by constructors,
or a proof stored beside the data?
-/
namespace CoreVector

/--
info: structure Vector.{u} (α : Type u) (n : Nat) : Type u
number of parameters: 2
fields:
  Vector.toArray : Array α
  Vector.size_toArray : self.toArray.size = n
constructor:
  Vector.mk.{u} {α : Type u} {n : Nat} (toArray : Array α) (size_toArray : toArray.size = n) : Vector α n
-/
#guard_msgs in
#print Vector

end CoreVector
