-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
/-!
# Grade.Mutation
Check 17 (AUTHORING §8.5, §8.8, lands before chapter 11): the learner's statement is proved
for the reference and evaluates to false on every hand mutant and every killable systematic
mutant over the hidden inputs. The probes are appended to `Graded.lean` by the CLI; this
check reads their verdicts and constants.
Owner: GRADE builder.
-/

namespace Grade
open Lean Common

def checkMutation : Check := fun _ =>
  return #[Finding.mk' .mutation .fail
    "not implemented yet: the mutation check (§8.5 check 17) lands before chapter 11 (AUTHORING §16.1), so an item that needs it cannot pass yet"]

end Grade
