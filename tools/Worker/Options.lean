-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
/-!
# Worker.Options
The fixed options every elaboration runs with (AUTHORING §8.1, §8.10). The worker never relies
on Lake's `leanOptions`: plain `lake env lean` ignores them [V by red team].
Owner: WORKER builder.
-/

namespace Worker
open Lean

/-- The options for one file. `heartbeats` is the item's value, already capped by the CLI. -/
def fixedOptions (heartbeats : Nat) : Options :=
  let o : Options := {}
  let o := Elab.async.set o false
  let o := Elab.autoImplicit.set o false
  let o := Elab.relaxedAutoImplicit.set o false
  let o := maxHeartbeats.set o (min heartbeats Common.heartbeatCap)
  let o := o.set `format.width Common.ppWidth
  o

end Worker
