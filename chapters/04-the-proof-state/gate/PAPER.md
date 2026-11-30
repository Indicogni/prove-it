<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 04 paper item: the announcement, forward and backward

This part is graded by you, against "04-gate paper rubric" in
`chapters/04-the-proof-state/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric.

## 1. Fill in the blanks

The claim: if the tests pass, the change is reviewed and the build is staged, then the release may
be announced, under the three pipeline rules. This is the theorem `announce_forward` of
`ReleasePipeline.lean`.

> **Proof.** Let `testsPass`, `reviewed`, `staged`, `canMerge`, `canDeploy` and `canAnnounce` be
> propositions. Assume the merge rule (tests and review allow a merge), the deploy rule (a merge
> and a staged build allow a deploy) and the announce rule (a merge and a deploy allow an
> announcement). Assume also that the tests pass, the change is reviewed and the build is staged.
> We show that the release may be announced.
>
> (a) The tests pass and the change is reviewed, so by the merge rule
> \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_.
> (b) \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_
> (which rule, which two facts, and what it gives).
> (c) The announce rule needs \_\_\_\_\_\_\_\_\_\_\_\_ and \_\_\_\_\_\_\_\_\_\_\_\_; both hold by (a)
> and (b), so the release may be announced. ∎

Write the two missing pieces of (a) and (b), and the two blanks of (c). Then say which fact the
proof uses twice.

## 2. The same proof, backward

Each sentence of the proof above starts from facts you have and reaches a new fact: it works
forward, like `have`. Rewrite the proof so that it works backward from the goal, like `apply` or
`suffices`. Start with: "By the announce rule, it suffices to show that the change may be merged
and that the build may be deployed." Use the words "it suffices to show" at least once more.
Then say, in one sentence for each, which sentence of your backward proof matches which Lean line
of a proof that starts with `apply announceRule`.

## 3. A step that cannot be taken back

The teammate's attempt at `announce_now` (in `chapters/04-the-proof-state/demos/GateStuckEmergency.lean`)
reads, in words: "By the emergency rule, it suffices to show that there is an emergency." Every word
of that sentence is true. In two or three sentences, say why the proof is still stuck after it,
and what a reader of a paper proof should check before accepting a sentence of the form "it
suffices to show X".
