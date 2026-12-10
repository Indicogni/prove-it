-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvalRuns
Lesson 43-05: with no `import` beyond `Init`, does an `IO` action under `#eval` run while Lean
reads the file, and is `run_cmd` available? Outputs pinned with `#guard_msgs`.
-/
namespace EvalRuns

/-- info: this line ran while Lean read the file -/
#guard_msgs in
#eval (IO.println "this line ran while Lean read the file" : IO Unit)

/-- error: to use this command, include `import Lean.Elab.Command` -/
#guard_msgs in
run_cmd pure ()

end EvalRuns
