-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintExerciseTerms
Lesson 04-05, a self-check for after the exercises. Two longer scripts from 04-05-ex1 and
04-05-ex3, each with the term it builds. Open this file only after you have written your own term
for those items. The printed statements are wider than a line, so these checks ignore how the
output is split into lines (`whitespace := lax`).
-/
namespace PrintExerciseTerms

theorem may_comment_invited (invited member canView verified canComment : Prop)
    (inviteRule : invited → member) (viewRule : member → canView)
    (commentRule : canView → verified → canComment) (hInvited : invited) (hVerified : verified) :
    canComment := by
  apply commentRule
  · apply viewRule
    apply inviteRule
    exact hInvited
  · exact hVerified

/--
info: theorem PrintExerciseTerms.may_comment_invited : ∀ (invited member canView verified canComment : Prop),
  (invited → member) → (member → canView) → (canView → verified → canComment) →
    invited → verified → canComment :=
fun invited member canView verified canComment inviteRule viewRule commentRule hInvited hVerified =>
  commentRule (viewRule (inviteRule hInvited)) hVerified
-/
#guard_msgs (whitespace := lax) in
#print may_comment_invited

-- @gate-leak-ok reason=no gate statement has this shape (DECISIONS/open-04-04-gate-leak-false-match.md)
theorem release_ok_script (feeCapped feeFits sumsMatch releaseOk : Prop)
    (capFits : feeCapped → feeFits) (fitsSums : feeFits → sumsMatch)
    (releaseRule : sumsMatch → feeFits → releaseOk) (hCap : feeCapped) : releaseOk := by
  apply releaseRule
  · apply fitsSums
    apply capFits
    exact hCap
  · apply capFits
    exact hCap

/--
info: theorem PrintExerciseTerms.release_ok_script : ∀ (feeCapped feeFits sumsMatch releaseOk : Prop),
  (feeCapped → feeFits) → (feeFits → sumsMatch) → (sumsMatch → feeFits → releaseOk) →
    feeCapped → releaseOk :=
fun feeCapped feeFits sumsMatch releaseOk capFits fitsSums releaseRule hCap =>
  releaseRule (fitsSums (capFits hCap)) (capFits hCap)
-/
#guard_msgs (whitespace := lax) in
#print release_ok_script

end PrintExerciseTerms
