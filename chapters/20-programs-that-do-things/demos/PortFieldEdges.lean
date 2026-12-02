-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PortFieldEdges
Config fields that a port parser built on `String.toNat?` might not expect: a leading space, a
leading zero, an underscore between digits. Which of them read as a number, and which number?
-/
namespace PortFieldEdges

/-- info: none -/
#guard_msgs in
#eval " 80".toNat?

/-- info: some 80 -/
#guard_msgs in
#eval "080".toNat?

/-- info: some 80 -/
#guard_msgs in
#eval "8_0".toNat?

end PortFieldEdges
