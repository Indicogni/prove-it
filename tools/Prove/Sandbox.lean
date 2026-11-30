-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
/-!
# Prove.Sandbox
`--sandbox` (AUTHORING §8.3 step 8): write `comparator.json` (challenge module, solution module,
`theorem_names` = locked, kills and witnesses, `definition_names` = `learner_defs`, permitted axioms)
and run `lake comparator` in a self-contained copy; Linux hosts with unprivileged user namespaces
only; never `--inadvisably-no-sandbox`. Prints "checked in a sandbox".
Owner: CLI builder.
-/

namespace Prove
open Common

/-- `./prove check <ID> --sandbox`: the same item through lake comparator. -/
def cmdSandbox (_c : Ctx) (_args : List String) : IO UInt32 :=
  notImplementedIO "Prove.cmdSandbox"

end Prove
