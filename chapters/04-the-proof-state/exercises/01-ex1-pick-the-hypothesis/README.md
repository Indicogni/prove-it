---
id: 04-01-ex1
tier: warm-up
minutes: 5
lesson: 04-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pick the hypothesis

Three facts about one user of the share service sit in the context: `hSigned : signedIn`, `hVerified : verified` and `hMember : member`. Each theorem in the file asks for one of them.

1. Read the worked proof at the top of the file, an `example` (a proof without a name). Put the cursor at the end of its `exact hSigned` line and read the proof state: three objects of type `Prop`, three hypotheses, and the goal after the turnstile `⊢`.
2. Fill GAP g1 in `member_user`: hand over the hypothesis whose type is the goal.
3. Fill GAP g2 in `verified_user_again` the same way.

Each answer leaves two hypotheses unused, and the editor shows an unused-variable warning on each. That is expected here: the other two facts are distractors, and picking the right one is the exercise. `trivial` is turned off for this item.

Each graded theorem has a **witness** at the end of the file: the theorem applied to concrete truth values, with every hypothesis proved there. It is there so that the hypotheses are known to hold together, and the theorem is not true only because they never can. `./prove check` proves it once your proofs are done; lesson 05-05 tells the full story.

Repo path: `chapters/04-the-proof-state/exercises/01-ex1-pick-the-hypothesis/PickHypothesis.lean`

Done when: `./prove check 04-01-ex1` prints "goal met: pass".
