---
id: capstone-policy-engine-optimizer
tier: capstone
minutes: 240
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part 2: the optimizer

Policy packs grow by copy and paste. Conditions pick up `always` clauses left from a template, comparisons between two literals that someone filled in by hand, double negations from a generated rule; and two teams ship the same policy. Before a pack is loaded, a compiler pass, `optimize`, cleans it up:

1. `simplify` rewrites every condition from the leaves up: a comparison between two literals is decided now (`foldEq`, `foldLe`), and each connective is rebuilt by a folding constructor (`mkNot`, `mkAnd`, `mkOr`) that removes constants and double negations;
2. `prune` drops every policy whose condition became `never`: it can never apply;
3. `dedup` drops a policy when the same policy appears later in the pack.

An optimizer that changes a decision is worse than no optimizer: it turns a deny into an allow on a request nobody tested. This part proves that `optimize` changes no decision, then asks you to write the statement every condition simplifier should meet, as the team's acceptance test for the next one.

File: `capstones/policy-engine/optimizer/Optimizer.lean`. It repeats the language of part 1 unchanged; your part-1 lemmas are not visible here, so copy the ones you need (at least `anyMatch_iff`) into the `helpers` region.

## Step 1: the simplifier keeps every condition's value

1. **`simplify_sound`**: `(simplify c).eval r = c.eval r` for every condition and request. The way through is the **smart-constructor pattern**. Do not induct on `c` and look inside what `simplify` produced: that case split explodes. Instead, prove one small lemma per helper, in the `helpers` region, each by cases on its arguments:

   | Lemma | Statement |
   |---|---|
   | `mkNot_eval` | `(mkNot c).eval r = !(c.eval r)` |
   | `mkAnd_eval` | `(mkAnd c d).eval r = (c.eval r && d.eval r)` |
   | `mkOr_eval` | `(mkOr c d).eval r = (c.eval r \|\| d.eval r)` |
   | `foldEq_eval` | `(foldEq a b).eval r = (Cond.eq a b).eval r` |
   | `foldLe_eval` | `(foldLe a b).eval r = (Cond.le a b).eval r` |

   `cases c <;> cases d <;> simp [mkAnd, Cond.eval]` closes `mkAnd_eval`: one small goal for each pair of constructors, each one line of `Bool` algebra. For `foldEq`, after the cases on `a` and `b` one goal is left with an `if` on two literal values: `rename_i` names them, and `by_cases` on their equality finishes. For `foldLe`, the goal left is a `match` on the two values: split them first with `cases x <;> cases y`, and one goal, two numbers, is left for `by_cases` on `m ≤ n`. Then the induction on `c` uses only the lemmas, never the inside of `simplify c`.

   The helpers come before the locked theorems, so put the induction itself in a helper too, and finish `simplify_sound` with it: `optimize_equiv` needs it from inside the `helpers` region.

One rewrite looks safe and is not: an optimizer that rewrote `x == x` to `always` would be wrong here. When the attribute is missing, `x == x` compares two missing values, and the language fails closed: the comparison is `false`. `simplify` folds only comparisons between two literals, which are never missing.

## Step 2: the whole pass changes no decision

2. **`optimize_equiv`**: `authorize (optimize ps) r = authorize ps r`. One step of the pass at a time, each as a statement about `anyMatch` in the `helpers` region:
   - `simplifyPolicy` leaves `p.applies r` unchanged (step 1), so mapping it over the pack leaves `anyMatch e r` unchanged: induction on the pack.
   - `prune` drops only policies whose condition is `Cond.never`, and such a policy never applies: induction on the pack, with `by_cases h : q.cond = Cond.never`.
   - `dedup` keeps the same members: `p ∈ dedup ps ↔ p ∈ ps`, by induction, with `by_cases h : q ∈ qs`. Then the argument of part 1's `authorize_congr` gives the same `anyMatch`.

   Chain the three with `rw`, then unfold `authorize`.

## Step 3: the statement a simplifier must meet

The proof of step 1 says that `simplify` is **sound**: it never changes a value. Soundness alone accepts the laziest simplifier of all, `fun c => c`, which changes nothing because it does nothing. A team that asks for a simplifier wants more than that, and the next simplifier may be written by someone else, or by an agent. Write the acceptance test.

3. **`spec`** (region `s1`). `spec opt` should hold exactly for simplifiers `opt` you would accept. Write it for one condition and one request taken together as a pair `x : Cond × Request`, `∀ x : Cond × Request, …`, with `x.1` the condition and `x.2` the request (lesson 25-01's pair form), so that the grader can decide it on a list of pairs. The file supplies two notions you may need:
   - `Cond.size c`: one for each constant, comparison and `has`, plus one for each connective;
   - `Cond.folded c`: `true` when no constant sits under a connective, no negation sits directly on a negation, and no comparison has a literal on both sides. A constant alone, at the top, is folded: when folding leaves only a constant, `simplify` returns `Cond.always` or `Cond.never`. It does not detect a condition that is always true for another reason, such as `has k` or not `has k`: `Cond.or (Cond.has "mfa") (Cond.not (Cond.has "mfa"))` comes back unchanged.

   **Vocabulary.** Your statement may use `Cond` and the functions under its name (`Cond.eval`, `Cond.size`, `Cond.folded`), `Request`, pairs and `.1`, `.2`, `Bool`, `Nat`, `=`, `≤`, `∧`, `∀` and the rest of logic. It may not use `simplify`, the helpers `mkAnd` and the rest, `foldEq`, `foldLe`, or `Term` and `Val`: a statement that names the code it judges, or rebuilds it, inherits that code's bugs.
4. **`spec_ref`**: `spec simplify`. Prove one lemma per helper for each property your statement asks about, as in step 1, and an induction for each. For sizes, `omega` finishes once each helper's lemma is in hand (`(mkAnd c d).size ≤ c.size + d.size + 1`, and so on). For `Cond.folded`, the helper lemmas take the folded arguments as hypotheses (`c.folded = true → d.folded = true → (mkAnd c d).folded = true`): cases on the arguments, then `simp_all [mkAnd, Cond.folded, Cond.isConst]`, which also uses the hypotheses it rewrites; a plain `simp` leaves goals about `isLit`.

**How the grader judges `spec`.** It decides `spec` on a hidden list of pairs (conditions with missing attributes, constants under connectives, double negations, literal comparisons, the pack's freeze) for each wrong simplifier the course wrote, and for wrong versions it makes itself by changing one piece of `simplify`. Each wrong simplifier written by hand that your statement still accepts is reported by its author's one-line description, such as "Ships the pass as a no-op for now"; the ones the grader made by changing a piece of `simplify` are counted in one line. Each such line names a property your statement forgot. A statement that rejects everything cannot pass, because you must prove `spec_ref`.

Run `./prove axioms capstones/policy-engine/optimizer/Optimizer.lean`, then `./prove check capstones/policy-engine/optimizer`.

## Then write it up

Fill in the part-2 blocks of `templates/STATEMENTS.md`, including one block for `spec` with each wrong simplifier it rejects. In `templates/DECISIONS.md`, say which policies count as dead, and what `optimize_equiv` does not say (how fast the optimized pack runs, whether the pass does any work). Then go on to `sessions/README.md`.

Done when: `./prove check capstones/policy-engine/optimizer` prints "goal met: pass" for `Optimizer.lean`.
