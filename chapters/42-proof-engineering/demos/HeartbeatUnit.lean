-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# HeartbeatUnit
Lesson 42-01: what Lean's default heartbeat caps are on this pin, read from Lean's own option
declarations: one cap for each declaration, one for each instance search.
-/
namespace HeartbeatUnit

#eval Lean.maxHeartbeats.defValue -- @at decl

#eval Lean.Meta.synthInstance.maxHeartbeats.defValue -- @at search

end HeartbeatUnit
