-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
/-!
# Grade.Vocabulary
Check 11 (AUTHORING §8.5, lands before chapter 11): the bodies of `learner_defs` and
`learner_statements`, followed through learner declarations, reference only the item's
`vocabulary` plus the logical core. The reference implementation, mutants and objects are
always forbidden here.
Owner: GRADE builder.
-/

namespace Grade
open Lean Common

def checkVocabulary : Check := fun _ =>
  return #[Finding.mk' .vocabulary .fail
    "not implemented yet: the vocabulary check (§8.5 check 11) lands before chapter 11 (AUTHORING §16.1), so an item that needs it cannot pass yet"]

end Grade
