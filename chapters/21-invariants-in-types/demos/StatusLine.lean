-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StatusLine
Lesson 21-02, the chapter hook revisited. `statusOfLine` takes a line that carries its own proof of
length, a value of a subtype, and reads index 2 with no check. `statusOfLine'` writes the proof of
the read in place. Where does that proof come from, and who had to build it?
-/
namespace StatusLine

/-- An access-log line split on spaces, stored with a proof that it has at least three fields. -/
abbrev FullLine := {fields : Array String // 2 < fields.size}

/-- The status of a full line: no `if`, no `!`, no `?`. -/
def statusOfLine (line : FullLine) : String := line.val[2]

/-- The same read, with the proof written in place after the quote mark. -/
def statusOfLine' (line : FullLine) : String := line.val[2]'line.property

/-- The two reads are the same function. -/
theorem same_read (line : FullLine) : statusOfLine line = statusOfLine' line := rfl

/-- info: "200" -/
#guard_msgs in
#eval statusOfLine ⟨#["GET", "/health", "200"], by decide⟩

end StatusLine
