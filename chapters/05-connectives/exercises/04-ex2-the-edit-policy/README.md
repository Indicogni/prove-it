---
id: 05-04-ex2
tier: core
minutes: 8
lesson: 05-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The edit policy, as code

Until now the share policy was a list of rules about bare propositions. Here it is code a service could run: two enumerations, `Role` (owner, editor, viewer) and `Status` (active, suspended), and a function `canEdit : Role → Status → Bool` written as a `match` with one row per pair (chapter 02). The theorems are about that function, for every role and every status.

1. `suspended_cannot_edit`: whatever the role, a suspended account cannot edit. Lean computes `canEdit` only once the role is a known constructor, so split on the role first; each of the goals then holds by computation. One line with `<;>` does it.
2. `can_edit_iff`: a user can edit exactly when the account is active and the role may edit while active. `constructor` and the two `case` blocks are supplied, each with its `intro`. In each GAP, split on the status `s`. In the active case, build the goal from `h` (`rfl` proves `Status.active = Status.active`).
3. In each suspended case the hypothesis is impossible. In `case mp`, once the role is known too, `h` computes to `false = true`; in `case mpr`, `h.1` says `Status.suspended = Status.active`. An equation between two different constructors has no proof, so `exact nomatch` on it closes the goal, as for a proof of `False` (05-03). If Lean answers "Missing cases" with a lone `_`, the equation still mentions the unknown role `r`, so `canEdit` cannot compute yet: split on `r` first, as the lesson's section "An impossible equation, and when Lean can see it" shows.

Neither theorem has hypotheses about the world: they hold for the function as written, so there is no witness to supply.

File: `chapters/05-connectives/exercises/04-ex2-the-edit-policy/EditPolicyCore.lean`. Edit only the GAP regions.

Done when: `./prove check 05-04-ex2` prints "goal met: pass".
