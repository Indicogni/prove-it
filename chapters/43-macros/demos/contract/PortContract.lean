-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PortContract
Lesson 43-05: the contract `HonestTacticMacro.lean` is checked against with `./prove ai-check`:
two facts about port numbers. The proofs are left as `sorry`; a contract fixes statements, not
proofs.
-/
namespace PortContract

/-- Port 22 is a privileged port: it is below 1024. -/
theorem ssh_privileged : 22 < 1024 := by
  sorry

/-- Port 8080 is not a privileged port. -/
theorem web_alt_unprivileged : ¬ 8080 < 1024 := by
  sorry

end PortContract
