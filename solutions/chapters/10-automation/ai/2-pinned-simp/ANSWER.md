<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-ai2 · Answer

**Verdict: correct.** Tag: `correct`. Revealed by: `axioms`, with the `simp?` comparison.

Every part of the assistant's claim holds. The evidence:

- **The build.** As shipped, `./prove check 10-ai2` prints the AI item's starter line with "elaborated: no errors" and no warning. The statement is the teammate's, unchanged: one more retry adds its delay and one reconnect.
- **The `simp?` comparison.** With `simp? [elapsedMs]` in place of the assistant's line, the check prints a `Try this` line whose `simp only` list is the assistant's list, the same six names in the same order (pinned in `residue/SimpEvidence.lean`). The goal left for `omega` is the same before and after the change (pinned there too), so `omega` finishes on the same goal, as the message says.
- **The names.** `elapsedMs` is the teammate's definition and `totalWait_concat` the library's lemma, both in the file. `List.length_append` (lesson 07-05), `List.length_cons` and `List.length_nil` (lesson 10-01) and `Nat.zero_add` (lesson 07-02) are core Lean lemmas. Each exists, and `simp?` listed each one, so `simp` used each one.
- **The axioms.** `./prove axioms` lists `propext` and `Quot.sound` for `elapsedMs_concat`: standard axioms, no `sorryAx`, nothing declared in the file. The same two come from `totalWait_concat`, which the proof uses.
- **The kills.** `kills_m1` (no reconnect) and `kills_m2` (no new delay) are proved at `ds := []`, so two plausible wrong statements are refuted, and the check proves both.

With the marker deleted, `./prove check 10-ai2` prints "goal met: pass".

**What the evidence does not show.** "`simp` uses each name" is not "the proof needs each name": with `Nat.zero_add` removed from the list, `simp` leaves `0 + 1` in the goal, and `omega` still closes it. A `simp?` list records what `simp` did, not a minimal proof. And the lemma is about `elapsedMs` as the file defines it: a reconnect that takes longer than 1 ms is outside the model.

**What this pinning buys.** If a later library version renames `totalWait_concat` or drops a `@[simp]` tag, this proof fails with an unknown identifier on the `simp only` line, or keeps working, because it never relied on the tag. It does not change quietly, which is the failure 10-ai1 showed.
