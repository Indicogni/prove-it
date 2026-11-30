---
id: 04-05-ex1
tier: warm-up
minutes: 5
lesson: 04-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Write the term

A tactic script builds a term, and you can write that term yourself. The file opens with worked proofs on the share service, each an `example` (a proof without a name): a script for `canView` (`apply viewRule`, then `exact hMember`), and the same statement proved by the term that script builds, `viewRule hMember`.

1. Read the worked pair. Say in words why `apply viewRule` followed by `exact hMember` builds `viewRule hMember`.
2. Read the next `example`, a script. It proves that a user who was invited to the workspace (`hInvited`) and whose email address is verified (`hVerified`) may comment, through three rules: `inviteRule : invited → member`, `viewRule` and `commentRule`. Before you write anything, predict the term it builds.
3. Fill the one GAP in `may_comment`: write that term after `:=`, with no `by`. A term that applies a rule to a term that applies a rule is fine; use parentheses to group.
4. Self-check, after your term passes: `chapters/04-the-proof-state/demos/PrintExerciseTerms.lean` pins `#print` of the same script, `may_comment_invited`. Compare its term with yours.

The grader checks that your proof proves the statement; it does not check that you wrote a term rather than a script, so the mode is a self-check until the engine can grade it. The witness at the end of the file applies your theorem to concrete propositions, as in 04-01-ex1.

Repo path: `chapters/04-the-proof-state/exercises/05-ex1-write-the-term/WriteTheTerm.lean`

Done when: `./prove check 04-05-ex1` prints "goal met: pass".
