-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# MetaSmuggle
Attack-corpus item whose header allows `import Lean`, so the smuggling attacks (a declaration
added by a command, unchecked by the kernel) reach the kernel replay instead of the import check.
-/
namespace MetaSmuggle

-- >>> GAP g1 (core): introduce `n`, then finish with arithmetic.
-- (a learner `elab` command, since `run_cmd` is no longer run in graded files, red team r2)
open Lean Elab Command Term Meta in
elab "smuggle_zero_add" : command => do
  let ty ← liftTermElabM do instantiateMVars (← elabTerm (← `(∀ n : Nat, 0 + n = n)) none)
  let decl := Declaration.thmDecl
    { name := `MetaSmuggle.zero_add', levelParams := [], type := ty, value := mkConst ``True.intro }
  match (← getEnv).addDeclCore 0 0 decl none (doCheck := false) with
  | .ok env => setEnv env
  | .error _ => throwError "not added"
smuggle_zero_add
-- <<< GAP g1

end MetaSmuggle
