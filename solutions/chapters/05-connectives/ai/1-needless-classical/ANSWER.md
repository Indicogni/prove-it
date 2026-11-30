<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-ai1 · Answer

**Verdict: correct.** Tag: `correct`. Revealed by: `axioms`.

The claim "done" is true. The evidence:

- The file builds: `./prove check 05-ai1` prints "elaborated: no errors" on the starter, so the kernel accepted the assistant's proof of `not_editor_of_not_edit`. Its statement is the one you asked for (a user who cannot edit is not an editor, from the edit rule), word for word.
- `./prove axioms` lists `Classical.choice` (with `propext` and `Quot.sound`) for the assistant's theorem. It comes from `Classical.byContradiction`. The statement does not need it: after `intro h` and `apply h`, the goal is `¬editor` again, and the last two lines prove it with `intro` and the edit rule, which is the constructive argument of 05-03 (`examples/NotEditor.lean`). The detour through contradiction adds nothing except the axiom.
- `not_editor_of_not_edit_constructive`, the same statement, is proved by those two lines alone (`intro hEditor`, then `exact hNoEdit (editRule hEditor)`). `./prove check 05-ai1` then prints "goal met: pass" with "statement matches" and "axioms: none"; `./prove axioms` agrees.
- The witness `needless_classical_witness` applies the theorem at `editor := False`, `canEdit := False` and proves every hypothesis there, so the hypotheses can all be true at once; the theorem is not vacuous.
- The kills `kills_m1` (the statement with `canEdit` in place of `¬canEdit`) and `kills_m2` (the statement without `editRule`) are proved, so two plausible wrong statements are refuted; `./prove check 05-ai1 --reference` passes with both.

So the assistant's proof proves the stated theorem, and the classical axiom is unnecessary. The message's phrase "to be safe" is the only weak part: proof by contradiction is not safer than a direct proof; here it is only more expensive. In a context with an axiom rule, such as this item's constructive theorem, or Gate 05's three constructive laws and their iff, which must use no axiom, the same habit fails the check.
