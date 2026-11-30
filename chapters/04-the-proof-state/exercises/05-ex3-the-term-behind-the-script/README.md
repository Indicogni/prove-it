---
id: 04-05-ex3
tier: stretch
minutes: 15
lesson: 04-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The term behind the script

This item is off the clock. Write two proofs as single terms, with no `by` anywhere.

1. **The payout release.** Lesson 04-04's escrow service may release a payout when the fee is capped. The file restates it as an `example` (a proof without a name), a backward script with `apply` and bullets. Fill GAP g1 in `release_ok` with the term that script builds. Read the script one `apply` at a time: each `apply rule` becomes `rule` applied to the terms of the goals it leaves, in order.
2. **A share chain of three rules.** `share_chain`: a member of the workspace (`hMember`) whose email address is verified (`hVerified`) and who is signed in (`hSigned`) may share. No script is given. Fill GAP g2 with one term. Work from the goal `canShare` back to the facts, and write the outermost rule first.
3. Self-check, not graded, once both terms pass. Add `#print release_ok` and `#print share_chain` directly above the line `end TermBehindScript`, and put the cursor on each: the Infoview shows the term Lean kept. In the terminal, `./prove check 04-05-ex3` then refuses the file, because the two lines sit outside the GAPs, and the raw log it names (`.prove-out/04-05-ex3.log`) holds the printed terms. Compare your `release_ok` term with the one `#print release_ok_script` shows in `chapters/04-the-proof-state/demos/PrintExerciseTerms.lean`, which pins the same script; if they differ, find where. Then delete the two lines and check again.

The grader checks that each proof proves its locked statement; it does not check whether you wrote a term or a script. Step 3 is how you check the mode yourself. `trivial` is turned off for this item, and each theorem has a witness at the end of the file.

Repo path: `chapters/04-the-proof-state/exercises/05-ex3-the-term-behind-the-script/TermBehindScript.lean`

Done when: `./prove check 04-05-ex3` prints "goal met: pass".
