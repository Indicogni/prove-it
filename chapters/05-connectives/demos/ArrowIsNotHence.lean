-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ArrowIsNotHence
Misconception M14 in one error (lesson 05-01). The share policy's edit rule is an implication:
signed-in editors may edit. Having the rule is not having `canEdit`: `rule` is a function that
waits for a proof of `signedIn ∧ editor`, and this statement supplies none, so it cannot be
proved. The sidecar `ArrowIsNotHence.check.toml` expects the type mismatch.
-/
namespace ArrowIsNotHence

theorem edit_from_rule (signedIn editor canEdit : Prop)
    (rule : signedIn ∧ editor → canEdit) : canEdit := by
  exact rule

end ArrowIsNotHence
