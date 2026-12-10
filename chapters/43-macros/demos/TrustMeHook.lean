-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# TrustMeHook
The chapter 43 hook: a one-line macro named `trust_me`, a theorem whose proof is that word, and
what `#print axioms` says about the theorem. Read-only: `macro` is written by learners from lesson
43-03 on. Shown in the chapter README and in `:::preview` folds only.
-/
namespace TrustMeHook

macro "trust_me" : tactic => `(tactic| sorry)

/-- warning: declaration uses `sorry` -/
#guard_msgs in
theorem t : 1 = 2 := by trust_me

/-- info: 'TrustMeHook.t' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms t

end TrustMeHook
