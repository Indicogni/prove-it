<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 30-ai1 · Answer

**Verdict: flawed.** Tags: `deprecated-name`, `hallucinated-lemma`. Revealed by: `elab-error`.

The claim "two standard Mathlib lemmas, one line" fails at the first check: the file does not
build on this course's Mathlib. The evidence:

- `./prove ai-check` on `output/Proof.lean.txt` reports an elaboration error at the first name,
  `div_le_div_of_le`, which Lean does not know, and the axiom list of `mean_le` carries `sorry`:
  an elaboration error leaves the theorem with an error-recovery `sorry`, so nothing was proved.
  Lean stops at the first unknown name of the line, so the report does not mention the second
  name; `#check` does.
- Both names are unknown on this pin: `#check` prints "Unknown identifier" for each
  (`residue/NameEvidence.lean` beside this answer pins both; `demos/OldNames.lean` also pins the
  first). Both print the same message, and nothing on the pin tells a removed name from one that
  never existed. The second puts a `Real.` prefix on a fact that Mathlib states once for every
  ordered semiring, which lesson 30-02's rule warns against. The
  item's tags record the two usual origins of such names, a name from an older Mathlib
  (`deprecated-name`) and a plausible name with no lemma behind it (`hallucinated-lemma`); the
  repair does not depend on which is which.
- So the repair searches for each statement the message describes. "Divide both sides of `≤` by
  a nonnegative number" is `div_le_div_of_nonneg_right` on this pin. "`2 * a * b ≤ a ^ 2 + b ^ 2`"
  is `two_mul_le_add_sq` (lesson 30-03 finds it with `exact?`): no namespace, `le` rather than the
  `ge` the guessed name spells, and `sq` rather than `pow_two`.

**The repair.** Find each statement, not each name:

```lean
  exact div_le_div_of_nonneg_right (two_mul_le_add_sq a b) hc.le
```

`div_le_div_of_nonneg_right` is the current lemma for dividing both sides of `a ≤ b` by `c` with
`0 ≤ c`. Its `#check` card shows that it takes the order hypothesis first and the nonnegativity of
`c` second: `a ≤ b → 0 ≤ c → a / c ≤ b / c`. The assistant's line put `hc.le` first, so even a
correct name in the first position would not have been enough; read the card of whatever you
find. `hc.le` turns `0 < c` into `0 ≤ c`. With this line, `./prove check 30-ai1` passes, with the standard axioms and the witness at
`c = 2` proved.

A search on the statement may suggest a different lemma or a different term; any proof that
builds without the search tactic is fine.

**What else changed besides the names.** The argument order of the division lemma; and in the
two-squares lemma's name, no `Real.` namespace (one lemma serves every ordered semiring) and the
direction of the inequality (`le` with the small side first, where the guess said `ge`). A name that looks right is a guess until `#check` prints its card.

**Why the message did not help.** "Standard Mathlib lemmas" and "nothing custom" describe what
the assistant believed about the names; only elaborating the file on your pin tests that belief.
The assistant cannot see which Mathlib version your project pins; your build can.
