---
id: 04-04-ex2
tier: core
minutes: 8
lesson: 04-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The share service, forward

The share service decides who may view, comment on and share a document. Its rules are hypotheses: `viewRule : member → canView` (a member of the workspace may view), `commentRule : canView → verified → canComment` (a user who may view and whose email address is verified may comment) and `shareRule : canComment → signedIn → canShare` (a user who may comment and is signed in may share). Work forward: build named facts from the hypotheses until the goal is one step away.

1. `may_share`: the two `have` lines are supplied with their names and statements, `hView : canView` and `hComment : canComment`. Fill GAPs g1 and g2 with the proof of each fact (a term, after `:=`), then fill g3 with the last step.
2. `may_export`: a new rule, `exportRule : canView → canComment → canExport` (a user who may view and comment may export the document), needs `canView` twice. Fill GAP g4 yourself: name `hView : canView` first, then `hComment : canComment`, then finish.
3. `may_comment_first`: the last step comes first. The line `suffices hView : canView by` is supplied: it says a proof of `canView` is enough. Fill g5, inside its block, with the step from `hView` to `canComment`. Then fill g6: start it with the checkpoint `show canView`, then prove it.

The grader checks what each proof proves, not which moves it uses: a single `exact` with a whole term passes these GAPs too. Naming facts with `have`, the `suffices` order and the `show` checkpoint are the practice this item is for.

Each theorem has a witness at the end of the file: the theorem applied to concrete values, which `./prove check` proves once your proofs are done.

This is the code variant. The math variant, 04-04-ex2m, practises the same skill on divisibility; do either.

Repo path: `chapters/04-the-proof-state/exercises/04-ex2-share-forward/ShareForward.lean`

Done when: `./prove check 04-04-ex2` prints "goal met: pass".
