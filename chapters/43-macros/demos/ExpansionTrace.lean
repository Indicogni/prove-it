-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ExpansionTrace
Lesson 43-01: a one-line macro `twice!` and the elaborator's own log of what it did with
`twice! 3`, printed by the option `trace.Elab.step`. Each indented line is one step; read the
term on each line. Output pinned with `#guard_msgs`.
-/
namespace ExpansionTrace

/-- `twice! x` stands for `x + x`. -/
macro "twice! " x:term:max : term => `($x + $x)

/--
info: 3 + 3 : Nat
---
trace: [Elab.step] ✅️ expected type: <not-available>, term
    twice! 3
  [Elab.step] ✅️ expected type: <not-available>, term
      3 + 3
    [Elab.step] ✅️ expected type: <not-available>, term
        binop% HAdd.hAdd✝ 3 3
      [Elab.step] ✅️ expected type: <not-available>, term
          3
        [Elab.step.result] 3
      [Elab.step] ✅️ expected type: <not-available>, term
          3
        [Elab.step.result] 3
      [Elab.step.result] 3 + 3
    [Elab.step.result] 3 + 3
  [Elab.step.result] 3 + 3
-/
#guard_msgs in
set_option trace.Elab.step true in
#check twice! 3

end ExpansionTrace
