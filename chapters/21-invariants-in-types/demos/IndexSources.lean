-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IndexSources
Lesson 21-01. Where can the proof that an index is in range come from? `secondOf` is handed a
fact that does not mention index 1 at all. `readOpt` states that the `?` reader of 09-06 is
something you already know from this lesson. Does Lean accept each, and how?
-/
namespace IndexSources

/-- The second field of a line that has at least three. -/
def secondOf (fields : Array String) (h : 3 ≤ fields.size) : String := fields[1]

/-- The `?` reader, written out. -/
theorem readOpt (fields : Array String) (i : Nat) :
    fields[i]? = if h : i < fields.size then some fields[i] else none := rfl

/-- info: "/health" -/
#guard_msgs in
#eval secondOf #["GET", "/health", "200"] (by decide)

end IndexSources
