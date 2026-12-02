-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IoCards
The `#check` cards of the library names lesson 20-04 uses: two list facts for its proof, the
word splitter and the printer helper for its program, and the names at the bottom of `IO`. Each
card shows the type. What does each one promise, and which of them could a proof unfold?
-/
namespace IoCards

/-- info: List.nil_append.{u} {α : Type u} (as : List α) : [] ++ as = as -/
#guard_msgs in
#check List.nil_append

/--
info: List.cons_append.{u} {α : Type u} {a : α} {as bs : List α} : a :: as ++ bs = a :: (as ++ bs)
-/
#guard_msgs in
#check List.cons_append

/-- info: String.splitOn (s : String) (sep : String := " ") : List String -/
#guard_msgs in
#check String.splitOn

/-- info: ToString.toString.{u} {α : Type u} [self : ToString α] : α → String -/
#guard_msgs in
#check ToString.toString

/-- info: IO.print.{u_1} {α : Type u_1} [ToString α] (s : α) : IO Unit -/
#guard_msgs in
#check IO.print

/-- info: IO.getStdout : BaseIO IO.FS.Stream -/
#guard_msgs in
#check IO.getStdout

/-- info: IO.RealWorld : Type -/
#guard_msgs in
#check IO.RealWorld

end IoCards
