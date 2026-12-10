-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Lean
/-!
# KindsMeta
The probes of `Kinds.lean` that need `import Lean` (metaprogramming, chapters 41, 43 and 44). They
live apart because `import Lean` changes the text of other probes' messages (the missing-printer
message of `#eval`). Same format: each `-- @kind <name> | <text prefix>` line starts a region.
-/
namespace KindsMeta
open Lean Elab Tactic

elab "close_with_trivial" : tactic => do
  (← getMainGoal).assign (mkConst ``True.intro)
  replaceMainGoal []

-- @kind kernel-type-mismatch | (kernel) declaration type mismatch
theorem kernelRefused : (1 : Nat) = 2 := by close_with_trivial

def tacticAct : TacticM Unit := pure ()

-- @kind monad-eval | Unable to synthesize `MonadEval` instance
#eval tacticAct

end KindsMeta
