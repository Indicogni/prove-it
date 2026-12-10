-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# Close
Selftest item for a hidden check that the kernel refuses (open-44-05-hidden-kernel-wording): the
learner writes an elaborator tactic, and the course's hidden suite uses it on a goal it has not
seen. A tactic that assigns a proof of the wrong type passes the elaborator, and the kernel refuses
the hidden theorem; Lean then keeps that theorem as an axiom.
-/
namespace Close
open Lean Elab Tactic

-- >>> GAP s1 (core): a tactic `close_true` that introduces every hypothesis and proves `True`.
elab "close_true" : tactic => do
  let _label : Name := `t
  evalTactic (← `(tactic| (intros; exact True.intro)))
-- <<< GAP s1

-- >>> GAP g1 (core): use your tactic.
theorem use_close : True := by
  close_true
-- <<< GAP g1

end Close
