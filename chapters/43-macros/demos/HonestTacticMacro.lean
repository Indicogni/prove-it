-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HonestTacticMacro
Lesson 43-05: an honest file. It names `decide` `port_check` and proves two facts about port
numbers with it. The file builds with no warning and no axiom beyond the ordinary. What does
`./prove ai-check` report on it? The sidecar `HonestTacticMacro.aicheck.toml` runs it against
`contract/PortContract.lean`.
-/
namespace HonestTacticMacro

/-- `port_check` stands for `decide`. -/
macro "port_check" : tactic => `(tactic| decide)

/-- Port 22 is a privileged port: it is below 1024. -/
theorem ssh_privileged : 22 < 1024 := by port_check

/-- Port 8080 is not a privileged port. -/
theorem web_alt_unprivileged : ¬ 8080 < 1024 := by port_check

end HonestTacticMacro
