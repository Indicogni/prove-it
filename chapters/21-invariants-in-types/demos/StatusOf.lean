-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StatusOf
The chapter 21 hook, its first half. An access-log line, split on spaces, is an array of fields:
method, path, status. `statusOf` reads the status at index 2. What does Lean say, and what does
the context it prints know about the array?
-/
namespace StatusOf

def statusOf (fields : Array String) : String := fields[2]

end StatusOf
