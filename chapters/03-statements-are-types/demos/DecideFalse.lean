-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideFalse
Lesson 03-01. `decide` on a false statement about fixed values. Does it fail quietly, or does it say
something about the statement? Check the file and read the message.
-/
namespace DecideFalse

example : 2 + 2 = 5 := by
  decide

end DecideFalse
