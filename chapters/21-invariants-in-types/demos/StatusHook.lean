-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# StatusHook
The chapter 21 hook. An access-log line, split on spaces, is an array of fields: method, path,
status. `statusOf` reads the status at index 2 and Lean refuses it. `statusOfLine` reads the same
index and Lean accepts it. What does the second one have that the first one lacks, and where did
it come from? Read-only: `statusOfLine` uses a subtype, which lesson 21-02 introduces.
-/
namespace StatusHook

/--
error: failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
fields : Array String
⊢ 2 < fields.size
-/
#guard_msgs in
def statusOf (fields : Array String) : String := fields[2]

def statusOfLine (line : {fields : Array String // 2 < fields.size}) : String := line.val[2]

/-- info: "200" -/
#guard_msgs in
#eval statusOfLine ⟨#["GET", "/health", "200"], by decide⟩

end StatusHook
