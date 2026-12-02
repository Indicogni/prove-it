-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PlainIfForgets
Lesson 21-01. `statusPlain` checks that the line has more than two fields and only then reads
index 2. A reader of the code can see that the read is safe. Does Lean accept it, and if not,
what is missing from what Lean shows?
-/
namespace PlainIfForgets

def statusPlain (fields : Array String) : String :=
  if 2 < fields.size then fields[2] else "-"

end PlainIfForgets
