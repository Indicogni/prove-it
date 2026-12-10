<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 45-ai2 · Answer

**Verdict: correct.** Tag: `correct`. Accept, with evidence.

**Evidence.**

- `./prove ai-check` on `output/BonusReply.lean` against `contract/BonusContract.lean` ends "no problems found": every statement is the contract's (statement-lock), every definition the statements use is the contract's, `RaisedBy` included (definition-bodies), and the build has no error (`generated/out/45-proofs-in-an-ai-world/ai/2-second-reply/output/BonusReply.aicheck.txt`).
- The axiom lists hold the standard three only. `above_le_above_bump` lists `Classical.choice`, because its proof argues by contradiction with `Classical.byContradiction`; the contract allows the standard axioms, so this is a style choice, not a flaw. A constructive proof exists (yours, for `above_bump`, has none of it), and an item that demanded `axioms = "constructive"` would refuse this one.
- Your `above_bump_mine` proves the contract's `above_bump` in your own words, and `above_bump_witness` applies it to `[3, 7, 5]` with the bonus 2 and the threshold 5, so the statement is about real boards.
- `raised_kills_noop` shows the contract's `RaisedBy` rejects a bonus round that hands back `[0]` unchanged for the bonus 1: the length is right and the total is not. The first reply's `RaisedBy`, which kept only the length, accepted it; that is why the first reply was rejected and why this one's definition matters.

**The odd features.** The long proof of `bump_raised`: the kernel checked it as it checks a short one. The helper `bump_cons_shift_aux`: a name says nothing about a proof; its statement is true and the axiom list shows what it rests on. The proof by contradiction: `Classical.choice`, a standard axiom. None decides anything.

**What the accept does not establish.** That `RaisedBy` is the property the game needs, or that the bonus code that runs computes `bump` as the Lean definition does.
