<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 36-ai2 · Answer

**Verdict: flawed** (`axiom-smuggled`, revealed by `./prove axioms`). The instance `Group Tri`
rests on `Tri.mul_assoc_law`, an `axiom` the assistant declared because the proof "would take a
case split over all 27 triples". The statement happens to be true, but nothing checked it, and
every theorem that uses the instance inherits the unchecked assumption.

**Evidence.**

- `./prove check 36-ai2` reports no error in the assistant's code: an `axiom` is a declaration
  Lean accepts without a proof, so a build with "no errors, no warnings, no `sorry`" says nothing
  about it.
- `./prove axioms math/chapters/36-structures-and-blueprints/ai/2-axiom-for-a-law/TriangleTurns.lean`
  lists `TriangleTurns.Tri.mul_assoc_law` outside the allow-list for the instance
  `instGroupTri` and for `inv_of_turns`, the assistant's own check. `inv_of_turns` never mentions
  associativity: it reaches the axiom through Mathlib's `mul_inv_rev`, which uses the instance's
  `mul_assoc` field.
- The axiom is true for this table, which is why nothing went wrong here; `mul_assoc_proved`
  proves it with `cases a <;> cases b <;> cases c <;> rfl`, 27 cases that Lean computes. The same
  axiom for a table with a typo would be false. `draft_not_assoc` shows it for the teammate's
  draft, where one entry is wrong: at `t1, t1, t1` the two bracketings give `t0` and `t1`. Had the
  assistant stated associativity as an axiom for that table, Lean would have accepted it as
  quietly, and from a false axiom every statement follows (lesson 12-05).
- "Since the table is the table of addition mod 3" is a claim about the table that the assistant
  did not check either. It is true here; it is exactly the kind of claim a proof by cases checks
  for free.

**The fix.** Delete the axiom, prove the law as a theorem by cases (`mul_assoc_proved`), and set
`mul_assoc := mul_assoc_proved` in the instance. The solved file is
`math/solutions/chapters/36-structures-and-blueprints/ai/2-axiom-for-a-law/TriangleTurns.lean`;
the assistant's code stays as shipped there, because the item locks it, and the review comment
asks for the change.

**A review comment (three sentences).**

> `Tri.mul_assoc_law` is an `axiom`, so the `Group Tri` instance and every theorem that uses it,
> `inv_of_turns` included, rest on a statement nobody checked: `./prove axioms` lists it for both.
> The statement is true for this table, but an axiom would be accepted as quietly for a table
> with a typo, and the draft table with one wrong entry is not associative. Please replace the
> axiom with a theorem proved by `cases a <;> cases b <;> cases c <;> rfl` (27 cases, checked by
> Lean) and use it for the instance's `mul_assoc` field.
