-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoListSorted
Does core Lean, on the course's pin, have a definition named `List.Sorted`? Ask with `#check`.
-/
namespace NoListSorted

/-- error: Unknown constant `List.Sorted` -/
#guard_msgs in
#check List.Sorted

end NoListSorted
