-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.Linter.ValidatePRTitle

/-!
# PrTitle
Lesson 46-02: Mathlib's continuous integration checks the title of every pull request with the
function `validateTitle`, which ships with Mathlib. Which of these two titles does it accept?
-/
namespace PrTitle

/-- info: #[] -/
#guard_msgs (whitespace := lax) in
#eval validateTitle "feat(LinearAlgebra): add the pair-sums map and its kernel"

/-- info: #["error: the PR title does not contain a colon"] -/
#guard_msgs (whitespace := lax) in
#eval validateTitle "Added pair sums"

end PrTitle
