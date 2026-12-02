---
id: capstone-stack-vm-fold
tier: capstone
minutes: 150
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part `fold`: the optimizer's whole promise

Part `vm` proved that `optimize` never changes the value of a rule. Now take the function that hands every rule back unchanged, `fun e => e`. It never changes the value of a rule either. It passes the soundness theorem and does nothing at all. A teammate who replaced the optimizer with it, "to be safe", would pass every soundness test you have.

So soundness is half of what an optimizer promises. The other half is that it does its job. In this part you write the whole promise as one statement, `spec opt`, about any function `opt` from rules to rules, and prove it for `optimize`. Then the grader runs your `spec` against wrong optimizers, some unsound and some lazy, and your statement must be false for each one. This is lesson 12-04's mutation testing, with you writing the statement instead of the kill.

Do this part before you open `impl/agent-handoff/` or `templates/CONTRACT.lean`: both contain a version of the check you write here, and opening either earlier marks this part "passed with help" (`HINTS.md`).

File: `capstones/stack-vm/fold/FoldSpec.lean`

## Step 1: what "folded" means

1. **`isFolded e`** (region `s1`) is a check you could run in a debug build: `true` when nothing is left in `e` that the optimizer would still fold. The optimizer folds two things, so a folded rule has neither of them, **anywhere** in it, not only at the top:
   - an operation `Expr.bin op a b` whose two operands `a` and `b` are both constants;
   - a comparison `Expr.cond c a b t e` whose two compared values `a` and `b` are both constants. (Its branches `t` and `e` may be constants; that is not something to fold.)

   Constants and fields are folded. An operation or a comparison that is not foldable itself is folded when all its parts are. Write it with `match e with` (lesson 02-03 matched on shapes nested inside a constructor). The hidden checks run your `isFolded` on rules where the foldable part is at the top, deeper inside, on either side of an operation, in the compared values of a comparison, and inside a branch.

## Step 2: the statement

2. **`spec opt`** (region `s2`) has the form `∀ p : Env × Expr, …`: for every request `p.1` and every rule `p.2`, what must hold of `opt p.2`. One pair instead of two separate `∀`s is what lets the grader decide your statement on a hidden list of pairs (lesson 25-01's pair form). Ask yourself, for each wrong optimizer you can imagine, which clause would reject it:
   - an optimizer that gets a value wrong, by folding `10 - 4` as `4 - 10`, or by keeping the wrong branch of `3 ≤ 3`;
   - an optimizer that does nothing, or folds only at the top, or stops at the branches of a comparison it cannot decide;
   - an optimizer that is right and leaves nothing foldable, but rewrites part of a rule into something **bigger**. The file supplies `size`, the number of nodes of a rule, which is also the length of its compiled code. Why would anyone write such an optimizer? Look for a rewrite that trades one expensive instruction for cheaper ones.

   Write each clause so that it can be decided: an equation between two `Int` values, a `Bool` check written as `= true`, a `≤` between two `Nat` values. You may not mention `optimize` in `spec` (the vocabulary refuses it): a statement such as `opt p.2 = optimize p.2` would accept `optimize` by definition and reject an optimizer that is right but different.

## Step 3: the proof

3. **`spec_ref`**: `spec optimize`. Start with `intro p`, then prove each clause for `p.2`; `exact ⟨…, …, …⟩` puts the pieces together. Each piece is an induction on the rule, so state it for any `e` first, either in the `helpers` region as a lemma or inside the proof with `have`.
   - The value clause is `optimize_sound` from part `vm`. Copy your proof.
   - The folded clause has the same case structure as the value clause. In the branch where the children did not both fold to constants, you know their shapes only partly: the `match` failed its first row, and `split` gives you that fact as a hypothesis. Name it, then take the shapes of the two optimized children one pair at a time; each pair is settled by unfolding `isFolded` with the induction hypotheses and that fact.
   - The size clause: the same case split, then unfold `size` and finish with linear arithmetic on the induction hypotheses (lesson 10-02). In the constant branch of a comparison, the kept branch is no bigger than the whole comparison.
4. Run `./prove check capstones/stack-vm/fold`. If your statement accepts a wrong optimizer, the report quotes that optimizer's author describing what they did, in one line, and names the lesson to revisit. It never tells you the clause to add: the description says what the optimizer does, and you decide which promise it breaks.

## What the grader checks

`./prove check` decides your `spec` on hidden pairs: for the reference `optimize`, where it must be true, and for each wrong optimizer the course wrote and each small change the engine makes to `optimize` that the reference statement rejects, where it must be false. It runs your `isFolded` on fixed rules, and checks `spec_ref` as usual: locked statement, standard axioms, the tactic policy.

Mutation decides your `spec` on a fixed list of rules, so it cannot tell a clause about every rule from a few tests on rules you chose. A `spec` that replaces a clause with such tests accepts some of the wrong optimizers, and it is not the statement this part asks for even where it happens to pass: each clause must be about `opt p.2` and `p.2`.

Not checked: whether the optimizer is fast, or whether it folds everything a cleverer optimizer could (`x - x` is always 0, and this optimizer leaves it alone). A statement that asks for more than `optimize` does cannot be proved for it, and the grader would then report `spec_ref` as unprovable, not your statement as wrong.

## Then write it up

In `templates/STATEMENTS.md`, one block per clause of your `spec`, with the wrong optimizer it rejects. In `DECISIONS.md`, say why `size` counts nodes and what else it could have counted. Part `handoff` comes back to that question.

Done when: `./prove check capstones/stack-vm/fold` prints "goal met: pass" for `FoldSpec.lean`.
