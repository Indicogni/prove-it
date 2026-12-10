-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# AgentTools
Which of the Lean FRO's agent tools ship with this course's toolchain? The executables whose names
start with `lean-beam`, in the `bin/` folder of the toolchain this file is checked with (`.exe`
dropped, so the list is the same on Windows).
-/
namespace AgentTools

/-- info: ["lean-beam", "lean-beam-mcp"] -/
#guard_msgs in
#eval show IO (List String) from do
  let bin := (← Lean.findSysroot) / "bin"
  let names := (← bin.readDir).toList.map fun e => e.fileName.replace ".exe" ""
  return (names.filter (·.startsWith "lean-beam")).mergeSort

end AgentTools
