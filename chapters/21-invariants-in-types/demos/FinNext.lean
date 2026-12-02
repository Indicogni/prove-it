-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FinNext
Lesson 21-03. `Fin` has its own `+`, which wraps. Why does `nextSlot` build its pairs by hand
instead of writing `cur + 1`? Try `cur + 1` at two types: `Fin cap` for any `cap`, and
`Fin (n + 1)`, a type that has at least one value; then `Fin cap` once more, with the caller
supplying an instance that says `cap` is not zero.
-/
namespace FinNext

/--
error: failed to synthesize instance of type class
  OfNat (Fin cap) 1
numerals are polymorphic in Lean, but the numeral `1` cannot be used in a context where the expected type is
  Fin cap
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
def nextAny (cap : Nat) (cur : Fin cap) : Fin cap := cur + 1

/-- The slot after `cur` in a buffer of `n + 1` slots, by `Fin`'s own addition. -/
def nextSucc (n : Nat) (cur : Fin (n + 1)) : Fin (n + 1) := cur + 1

/-- info: 0 -/
#guard_msgs in
#eval nextSucc 4 4

/-- info: 3 -/
#guard_msgs in
#eval nextSucc 4 2

/-- The same addition at `Fin cap`, for a caller who supplies an instance saying `cap` is not zero. -/
def nextNZ (cap : Nat) [NeZero cap] (cur : Fin cap) : Fin cap := cur + 1

/-- info: 0 -/
#guard_msgs in
#eval nextNZ 5 4

end FinNext
