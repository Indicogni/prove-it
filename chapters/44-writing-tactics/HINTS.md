<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 44 · Metaprogramming II: writing tactics

Four hints for every exercise, the review, the AI item, the Mixed item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the goal or of the term to build, and the function or step that handles it.
- **Hint 3** gives the first line, the key function, or the output to look at.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. Each gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 44-01 · The monad stack

### 44-01-ex1 hint 1
Count the constant leaves of a tree: every `Expr.const` node is one, wherever it sits, and a constant that appears twice counts twice. The hook's statement holds one `And` for each `∧`.

### 44-01-ex1 hint 2
The answer is a sum over the tree, so the function adds up the counts of a node's children. `Expr.app` has two children, the function and the argument. `Expr.forallE` and `Expr.lam` each have two `Expr` children, the binder type and the body; their other two fields are a name and a flag. A leaf that is not a constant counts 0.

### 44-01-ex1 hint 3
Five rows under `match e with`: `| Expr.const _ _ => 1`, then one row each for `Expr.app f a`, `Expr.forallE _ t b _` and `Expr.lam _ t b _` that adds the counts of the two `Expr` children, then `| _ => 0`.

### 44-01-ex1 hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/01-ex1-count-the-constants/CountConsts.lean`.

### 44-01-ex2 hint 1
Count how many `∀` and `→` stand in front of the conclusion, reading from the outside in, and stop at the first part that is neither. For the hook, `p`, `q` and the hypothesis `p ∧ q` are all binders.

### 44-01-ex2 hint 2
In the tree, those binders are a chain of `Expr.forallE` nodes, each one the body of the one before. A `forallE` has a binder type and a body: the chain goes on in the body. The binder type is the type of one hypothesis, and a `∀` inside it is part of that hypothesis, not a binder in front of the conclusion.

### 44-01-ex2 hint 3
Two rows: `| Expr.forallE _ _ b _ => hypCount b + 1` and `| _ => 0`.

### 44-01-ex2 hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/01-ex2-count-the-binders/HypCount.lean`.

### 44-01-ex2m hint 1
Walk the binders in front of the conclusion and count those whose type is a divisibility `x ∣ y`. In `Nat.dvd_trans` those are `h₁` and `h₂`; `a`, `b` and `c` have type `Nat`, and the conclusion is not a binder.

### 44-01-ex2m hint 2
The binders are a chain of `Expr.forallE` nodes; the binder type is the second field, and the chain goes on in the body. `x ∣ y` is `Dvd.dvd` applied to all its arguments, and `isAppOfArity` tests "this constant, applied to exactly this many arguments". Read the number off the divisibility tree in lesson 44-01: count the `app` nodes above `const Dvd.dvd`.

### 44-01-ex2m hint 3
`| Expr.forallE _ t b _ => (if t.isAppOfArity ``Dvd.dvd 4 then 1 else 0) + dvdHyps b`, then `| _ => 0`.

### 44-01-ex2m hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/01-ex2m-count-the-divisibility-hypotheses/DvdHyps.lean`.

### 44-01-st hint 1
Read the tree from the top: each `forallE` line is one binder, and the part below the last one is the conclusion. A `bvar k` counts binders outward from where it sits, the nearest at 0.

### 44-01-st hint 2
`A ↔ B` is a constant applied to `A` and `B`, so the conclusion's top node is an `app` whose function part leads down to that constant. For each `bvar`, first list the binders that enclose it, nearest first: the type of `h` sits under `c`, `b`, `a`; the conclusion sits under `h`, `c`, `b`, `a`.

### 44-01-st hint 3
The conclusion's root constant is the one under the two `app` nodes at the top of the conclusion. In the type of `h`, `bvar 2` is the third binder counting outward from `c`; in the conclusion, the third counting outward from `h`. The goal list is the state of the monad at the top of the stack.

### 44-01-st hint 4
The protected answers are `solutions/chapters/44-writing-tactics/exercises/01-st-read-the-tree/ANSWERS.toml`, and the model explanation is `EXPLAIN.md` in the same folder.

### 44-01 check your explanation
**A good answer, for `hypCount` (44-01-ex2):**

- *What this code computes, in my own words:* "In the tree, the length of the chain of `forallE` nodes that starts at the root. For the statement a reader sees, the number of names `intro` can introduce before the goal is the conclusion: every `∀` variable, implicit ones included, and every hypothesis. For the hook they are `p`, `q` and the hypothesis `p ∧ q`, although the hook has one hypothesis."
- *On which inputs it might surprise me:* "On a statement whose binders hide behind a name. `¬ p` is `Not p`, which unfolds to `p → False`, but the tree holds `app (const Not) p`, so `hypCount` says 0 where `intro` can introduce one name. The same for a `def` whose body is a `∀`. My function counts the tree as stored, not what it unfolds to; lesson 44-02's `whnf` is the tool for that."
- *What a test of it can and cannot tell me:* "The hidden checks ran it on a handful of trees and compared each result with a number. They tell me it is right on those trees and on trees of the same shapes. They cannot tell me about shapes nobody tried, such as `letE` or `mdata` at the root, where my catch-all row says 0."

**A good answer, for `dvdHyps` (44-01-ex2m):** "It counts the leading binders whose type is `Dvd.dvd` applied to four arguments: the divisibility hypotheses of a statement, `h₁` and `h₂` for `Nat.dvd_trans`. It would surprise me on a divisibility behind a definition, such as a course's `def Even' n := 2 ∣ n`: the hypothesis `Even' n` is a `const` applied to one argument, so it does not count. The tests checked a few statements, including one whose conclusion is a divisibility; they say nothing about `Int`, where the instance differs but the arity is the same, or about hypotheses written with `∃` in place of `∣`."

**A weak answer:** "It counts the hypotheses. It worked on all the tests."

**Why it is weak:** it does not say what is counted in the tree, so it cannot explain why the hook's count includes `p` and `q` as well as its one hypothesis, and it treats passing tests as a proof that the function is right on every input.

## 44-02 · Inspecting and building terms

### 44-02-ex1 hint 1
You write one `elab` command. Wherever the file says `pair% hp hq`, your program receives the two pieces of syntax `hp` and `hq` and must return one term: a proof of `p ∧ q`.

### 44-02-ex1 hint 2
It is `swap%` with less to do. Each argument is syntax, so elaborate it into an `Expr` first. The term to build is `And.intro` applied to the two proofs, and `mkAppM` fills in the two propositions `And.intro` takes in braces.

### 44-02-ex1 hint 3
The first line is `elab "pair% " a:term:max b:term:max : term => do`. The last line of the `do` block is a `mkAppM` call on ``` ``And.intro ``` with an array of your two elaborated arguments, in the order the conjunction names them.

### 44-02-ex1 hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/02-ex1-pair-two-proofs/PairElab.lean`.

### 44-02-ex2 hint 1
`mp% h a` should stand for `h a`: a proof of the conclusion of an implication, from a proof of the implication and a proof of its premise. It must also work when the implication is written `Implies p q`, and refuse, with its own message, anything that is not an implication or an argument that does not prove the premise.

### 44-02-ex2 hint 2
The shape to find is `Expr.forallE`: an implication `p → q` is a `∀` whose body does not use its variable ({{lesson 44-01}}). `Implies p q` shows that shape only after `whnf`. The premise is the binder type, the second field of `Expr.forallE`. Compare it with the type of `a` using `isDefEq`, not `==`: the hidden checks include a premise written one way and an argument whose type is written another way.

### 44-02-ex2 hint 3
After elaborating both arguments: `let t ← whnf (← inferType h)`, then `match t with`, with one row `| Expr.forallE _ premise _ _ =>` and a catch-all row `| _ =>` that throws. In the first row, `if (← isDefEq (← inferType a) premise) then return mkApp h a else throwError …`.

### 44-02-ex2 hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/02-ex2-apply-an-implication/MpElab.lean`.

### 44-02-ex2m hint 1
`dvd_mul% a b` should stand for a proof that `a` divides `a * b`, and refuse, with its own message, an argument that is not a natural number.

### 44-02-ex2m hint 2
The library fact is `Nat.dvd_mul_right a b : a ∣ a * b`: build it with `mkAppM`. Before that, ask `isDefEq` whether the type of each elaborated argument is `Nat`, written `Expr.const ``Nat []`. A numeral such as `3`, elaborated with `elabTerm a none`, has a type that is still a hole; `isDefEq` may fill holes on either side, so comparing that type with `Nat` fills it. Elaborating against `Nat` from the start, `elabTerm a (some nat)`, is the other way (`demos/InspectTerms.lean`, its last pin).

### 44-02-ex2m hint 3
After elaborating both arguments: `let nat := Expr.const ``Nat []`, then `if (← isDefEq (← inferType a) nat) then`, the same test for `b` nested inside, and `mkAppM ``Nat.dvd_mul_right #[a, b]` in the innermost branch. Each `else` throws a message that names the argument and its type.

### 44-02-ex2m hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/02-ex2m-a-divisor-of-a-product/DvdMulElab.lean`.

### 44-02-st hint 1
Each question is answered by one line of `demos/DefEqTable.lean`; question 1 asks you to read a line as `rfl` would. Then `twice_eq_sum` asks for a proof of the equation from the second line.

### 44-02-st hint 2
`rfl` succeeds exactly when the two sides are definitionally equal: the question `isDefEq` answers ({{lesson 07-01}}). `whnf` unfolds the head of a term and nothing inside it, so after unfolding `¬`, look at what is left as the argument.

### 44-02-st hint 3
For `twice_eq_sum`, read the second line of the table: if the answer is `false`, `rfl` fails, and a linear fact about natural numbers is a job for `omega` ({{lesson 07-05}}).

### 44-02-st hint 4
The protected answers are `solutions/chapters/44-writing-tactics/exercises/02-st-what-rfl-would-say/ANSWERS.toml`, the proof is `TwiceIsSum.lean` in the same folder, and the model explanation is `EXPLAIN.md` there.

### 44-02 check your explanation
**A good answer, for `pair%` (44-02-ex1):**

- *What I proved, and why the statement says what I meant:* "`both_hold`: from a proof of `p` and a proof of `q`, a proof of `p ∧ q`. My elaborator built `And.intro hp hq`; `mkAppM` filled in `p` and `q` from the types of the proofs, Lean checked the term against the statement `p ∧ q`, and the kernel checked the declaration. The statement is the one I meant because the conjunction names the two facts in the order I passed them."
- *Which hypothesis or definition, if changed, breaks it:* "Dropping `hq` leaves nothing to put on the right of the pair. Swapping the arguments inside my elaborator builds a proof of `q ∧ p`, which the statement refuses at the use."
- *What this proof does not establish:* "That `pair%` works on every pair of proofs. The kernel checked the uses in this file and in the hidden checks, one at a time; a use nobody wrote is not checked."

**A good answer, for `mp%` (44-02-ex2) or `dvd_mul%` (44-02-ex2m):** "`use_implies` proves `q` from `Implies p q` and `p`. It works because `whnf` unfolds `Implies` to `p → q`; if `Implies` were made irreducible, `whnf` would stop at the name, my `match` would take the catch-all row, and the use would fail with my own message. The kernel checked each use; my message on a wrong argument was checked only by me, in the editor." For `dvd_mul%`: "`Nat.dvd_mul_right` is the fact. Had I built `Nat.dvd_mul_left a b`, which states `a ∣ b * a`, the statement `x ∣ x * y` would refuse the term at the use, although `three_dvd` would still pass, because `7 * 3` and `3 * 7` compute to the same numeral. A wrong elaborator can pass a test on numerals."

**A weak answer:** "My elaborator proves conjunctions, and the kernel accepted it, so it is correct."

**Why it is weak:** the kernel checks terms, not programs. It accepted the terms the elaborator built for the uses in the file and the hidden checks; it says nothing about the elaborator on any other input, and nothing about its error messages.

## 44-03 · A first tactic

### 44-03-ex1 hint 1
On a goal `a ↔ b`, your tactic leaves two goals in its place: first `a → b`, named `mp`, then `b → a`, named `mpr`. The old goal is filled with a proof built from the two new holes. On any other goal it stops with a message.

### 44-03-ex1 hint 2
The goal is `Iff` applied to two arguments. A proof of `a ↔ b` is `Iff.intro` applied to a proof of `a → b` and a proof of `b → a` (lesson 05-04). Make each of those as a new hole with `mkFreshExprMVar`, giving it a type built by `mkArrow` and a name with `(userName := …)`, then fill the old goal and replace it by the two holes, as `split_and` does.

### 44-03-ex1 hint 3
Start from the shape of `split_and` in `examples/SplitAndHyp.lean`: change ``` ``And ``` to ``` ``Iff ```, the hole types to `← mkArrow a b` and `← mkArrow b a`, the names to `` `mp `` and `` `mpr ``, and ``` ``And.intro ``` to ``` ``Iff.intro ```. Each proof is then `split_iff`, and under each of two bullets `intro h` and a term that proves the other side.

### 44-03-ex1 hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/03-ex1-split-the-iff/SplitIff.lean`.

### 44-03-ex2 hint 1
After `intro h` in `and_swap`, the only hypothesis is `h : p ∧ q`, and the goals are `q` and `p`. Neither goal is the type of a hypothesis, but each is one half of one. The supplied `hyp_and` already loops over the context, skips hidden declarations, checks what it is given and fills the goal; `fromHyp` answers for one hypothesis: try it whole, then its two halves.

### 44-03-ex2 hint 2
In `fromHyp`, first ask `isDefEq decl.type target`. If that fails and `decl.type` is `And` applied to two arguments (`isAppOfArity`), compare each argument (`getArg!`) with the target, and build `And.left` or `And.right` of `decl.toExpr` with `mkAppM` for the one that fits. Anything else is `none`.

### 44-03-ex2 hint 3
Write `let ty := decl.type`; the answers are `some decl.toExpr`, `some (← mkAppM ``And.left #[decl.toExpr])`, `some (← mkAppM ``And.right #[decl.toExpr])` or `none`, chosen by `if ← isDefEq … then … else if …`. The proof of `and_swap` is `intro h`, `split_and`, then `hyp_and` under each of two bullets.

### 44-03-ex2 hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/03-ex2-look-inside-conjunctions/HypAnd.lean`.

### 44-03-ex2m hint 1
The goal is `a ∣ b`, and the tactic proves it when `b` is `a` times something. Core Lean has `Nat.dvd_mul_right a c : a ∣ a * c`; your candidate does not know `c`, so it leaves a hole for it. The supplied skeleton's `isDefEq` check compares the candidate's type with the goal, and that comparison fills the hole.

### 44-03-ex2m hint 2
`a ∣ b` is `Dvd.dvd` applied to four arguments, the last two being `a` and `b` (the gcd tactic of lesson 44-03 reads the same shape). Test the shape with `isAppOfArity`, read `a` with `getArg! 2`, make a hole of type `Nat`, and return `Nat.dvd_mul_right a ?c`. On any other goal, stop with `throwError` and a message that shows the goal.

### 44-03-ex2m hint 3
The hole is `← mkFreshExprMVar (mkConst ``Nat)` and the candidate is `mkAppM ``Nat.dvd_mul_right #[a, c]`, the last line of the `then` branch. Do not check or assign anything in `dvdCandidate`: the skeleton does both, in that order.

### 44-03-ex2m hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/03-ex2m-close-a-divisibility/DvdTactic.lean`.

### 44-03-st hint 1
Each `split_and` replaces the main goal, the first in the list, by two goals, and leaves the rest of the list as it was. Count the goals after each line, and read the name the Infoview prints after `case` on each.

### 44-03-st hint 2
After `r1`, the list holds the two sides of `(q ∧ r) ∧ p`. The second `split_and` acts on the first of them only. `split_and` names its new goals `left` and `right` every time, whatever names are already in the list. For question 7, read the first two pins in `demos/GoalListBookkeeping.lean`: a proof whose `#guard_msgs` has no docstring printed nothing.

### 44-03-st hint 3
Run `./prove goals chapters/44-writing-tactics/exercises/03-st-count-the-cards/CountTheCards.lean --anchors` and copy what it prints after `@r1` and `@r2`. The proof is finished by one `hyp` under each of three bullets: the tactics are those of `examples/SplitAndHyp.lean`.

### 44-03-st hint 4
The protected answers and proof are in `solutions/chapters/44-writing-tactics/exercises/03-st-count-the-cards/`.

### 44-03-ex3 hint 1
`glue` repeats one step until no goal is left: introduce an arrow, split a conjunction, or close a leaf with a hypothesis or a part of one. A leaf it cannot close stops it, with a message that shows the leaf.

### 44-03-ex3 hint 2
Write three functions above the `elab_rules`. One finds a proof of a target inside a hypothesis: the hypothesis itself if its type is the target, otherwise, when its type unfolds to `A ∧ B`, a proof inside `And.left h` or inside `And.right h`; it calls itself with one less fuel. One does a single step on the main goal, inside `withMainContext`: `whnf` the target; on `Expr.forallE`, `goal.intro` and replace the goal by the new one; on `And`, split as `split_and`; otherwise search the local context with the first function, skipping hidden declarations as `hyp` does. The last repeats the step while `getGoals` is not empty, with fuel.

### 44-03-ex3 hint 3
Start from the shape of `examples/SplitAndHyp.lean`: its `split_and` is your conjunction case, its `hyp` your leaf case. `goal.intro `h` returns a pair, the new hypothesis and the new goal; the new goal is its `.2`. The `elab_rules` body is one call, such as `glueLoop 100`.

### 44-03-ex3 hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/03-ex3-glue/Glue.lean`.

### 44-03 check your explanation
**Good answer (about `44-03-ex2`).** What I proved: `and_swap` says that for all propositions p and q, a proof of `p ∧ q` gives a proof of `q ∧ p`; `keep_second` says that `q` follows from hypotheses that include `q`. The tactic built the terms (the two projections of `h`, paired), and the kernel checked them against those statements. What breaks it: if the conjunction in a hypothesis hid behind a name such as `Both p q`, my `fromHyp` would see the constant `Both` at the head of its type, find no conjunction, and fail, though the theorems would still be true; `whnf` on the type would fix that, as the Stretch's `glue` does. What it does not establish: that `hyp_and` works on goals it was not run on. It looks one level deep, so from `(p ∧ q) ∧ r` it cannot get `p`, and its "no hypothesis" message is my claim, checked by nobody.

**Weak answer.** "I proved that `hyp_and` works, because all the checks passed."

**Why it is weak:** the theorems are about propositions, not about the tactic; the kernel checked the terms the tactic built for these goals and nothing about the tactic itself. "All the checks passed" names no statement, no definition that matters, and no limit.

## 44-04 · Proof by reflection

### 44-04-ex1 hint 1
Each theorem asks you to play the tactic: read the statement as a `Formula` over numbered atoms, name the atoms in a list, and let Lean check the decider's verdict. The supplied `sound` turns "`Formula.taut` computes to `true`" into the statement.

### 44-04-ex1 hint 2
`sound env f h` has type `f.eval env`. For the proof to be accepted, `f.eval env` must unfold to the goal, so `env` lists the propositions in the order of their atom numbers, and `f` has the same shape as the statement: `Formula.imp` for each `→`, `Formula.and` for each `∧`, `Formula.atom i` for the `i`-th proposition. `→` groups to the right: `a → b → c` is `a → (b → c)`. The proof `h` of `f.taut env.length = true` is `rfl`, which works only when the decider really computes `true` (the read-the-error block of 44-04).

### 44-04-ex1 hint 3
Peirce's law starts `sound [p, q] (Formula.imp (Formula.imp (Formula.imp (Formula.atom 0) (Formula.atom 1)) (Formula.atom 0)) …) rfl`; the outer arrow's right side is atom 0 again. For `curry_by_hand`, the list is `[p, q, r]` and the outer `Formula.imp` has `Formula.imp (Formula.and (Formula.atom 0) (Formula.atom 1)) (Formula.atom 2)` on its left. Compare each formula with `and_swap_by_hand` in `examples/DecideProp.lean`.

### 44-04-ex1 hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/04-ex1-reflection-by-hand/ReflectByHand.lean`.

### 44-04-ex2 hint 1
Start from the lesson's `decide_prop`: read the goal with `reify`, run `Formula.taut`, build `sound env f (Eq.refl true)`, check it, compare its type with the goal, assign. Then put two tests in front of the decider: one on the goal, one on each atom. A helper in `helpers` that walks `atoms.toList` and returns the first atom that fails the test (an `Option Expr`) keeps the tactic short.

### 44-04-ex2 hint 2
The test is `isProp e : MetaM Bool` ("is the type of `e` the sort `Prop`?"): `isProp (Nat → True → True)` is `true`, because a function into a proposition is a proposition, and `isProp Nat` is `false`. The helper is a recursion on the list: `| [] => pure none` and `| a :: rest => do let ok ← isProp a; if ok then … rest else pure (some a)`. In the tactic, `match ← firstNonProp atoms.toList with` gives the two cases. Keep `check proof` and `isDefEq (← inferType proof) target` too: they catch mistakes of your own construction that the atom test cannot see.

### 44-04-ex2 hint 3
If a hidden check reports that the message did not match on `Nat → True → True`, your tactic reached `check` before the atom test: test the atoms before you build the proof. If it reports the message on `Nat → Nat` with `Nat` instead of `Nat → Nat`, test the goal before you read it. If a hidden check reports an unknown free variable, the tactic read the goal outside `withMainContext`.

### 44-04-ex2 hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/04-ex2-the-decide-prop-tactic/DecidePropTactic.lean`.

### 44-04-ex2m hint 1
`a * (b * c) = c * (a * b)` holds because both sides multiply the same factors. Your tactic reads each side as a `MulTerm`, compares the sorted lists of atom indices, and, when they agree, hands `sound ρ a b (Eq.refl true)` to the goal.

### 44-04-ex2m hint 2
An equation `lhs = rhs` is `Eq` applied to three arguments: the type, `lhs` and `rhs`. `isAppOfArity ``Eq 3` tests the shape, and `getArg! 1` and `getArg! 2` take the two sides (lessons 44-01 and 44-02). The supplied `reifySides` reads both with one atom table, so that `a` gets the same index on both sides. `sound` takes four explicit arguments, and `mkApp3` takes three: apply one more with `mkApp`. An unknown free variable in a hidden check means the tactic read the goal outside `withMainContext`.

### 44-04-ex2m hint 3
The reading is one line: `let (a, b, atoms) ← reifySides (target.getArg! 1) (target.getArg! 2)`. Compare `a.atomsOf == b.atomsOf`. The list of atoms has type `List Nat`, so its entry type is `mkConst ``Nat`. The comparison `isDefEq (← inferType proof) target` is what refuses `x = x` for an integer `x`: the proof `sound` builds is about natural numbers.

### 44-04-ex2m hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/04-ex2m-the-mul-ac-tactic/MulAc.lean`.

### 44-04-ex3 hint 1
Three jobs beyond the Core. `Formula.falsifier n f` finds a row of the truth table in which `f` is false, or answers `none`. The tactic must work on the closed hook `∀ p q : Prop, …`, where the Core's tactic reads the whole statement as one atom. And when it refuses a goal, its message names a row from `Formula.falsifier`.

### 44-04-ex3 hint 2
For the falsifier, fold over the rows: `(assignments n).foldr (fun v rest => …) none`, where the step keeps `rest` when `f.evalB v` is `true` and answers `some v` when it is `false`, so the first false row wins. For the closed form, introduce the leading binders whose type is `Prop` itself before you read the goal: a binder `p : Prop` is an `Expr.forallE` whose binder type is `Expr.sort Level.zero`, and `goal.intro n` returns the new hypothesis and the new goal (lesson 44-04, deeper fold "Opening binders inside a tactic"). Do not introduce a hypothesis such as `h : p ∧ q`: its type is a proposition, not `Prop`, and the reader needs it as the left side of `→`. After the introductions you hold a new goal, with a new local context: read it there (`goal.withContext`), and put it on the goal list with `replaceMainGoal`.

### 44-04-ex3 hint 3
`introProps (fuel : Nat) (goal : MVarId) : MetaM MVarId` in `helpers`, matching on `fuel` (`| 0 => pure goal` and `| fuel + 1 => …`) and then on `← goal.getType`, with a row `| Expr.forallE n (Expr.sort Level.zero) _ _ =>` that calls `goal.intro n` and recurses on the new goal with the smaller `fuel`. The message can print the atom table and the row side by side: `m!"… the atoms {atoms.toList} have the truth values {row} …"`. If a hidden check reports an unknown free variable, the tactic read the new goal outside its own context.

### 44-04-ex3 hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/04-ex3-closed-form-and-a-row/DecidePropClosed.lean`; its model answer is `EXPLAIN.md` in the same folder.

### 44-04-st hint 1
Each pinned `#print` in `demos/ReifyReadings.lean` is `sound`, then a list, then a formula, then `Eq.refl true`. The list is the reader's atom table: entry `i` is atom `i`. The proof you write is the `#print`ed term for `twice`, with `rfl` in place of `Eq.refl true`.

### 44-04-st hint 2
The reader walks the goal from the left and adds an atom to the table the first time it meets it; `isDefEq` makes a repeated proposition reuse its index. A truth table has a row for each assignment of truth values to all the atoms: two choices per atom, multiplied. The kernel runs the part that computes a `Bool`. The classical axiom comes from the step in `sound` that reads a proposition as a truth value.

### 44-04-st hint 3
For `twice`, the table is `[q, p]`. For `app_atoms`, read the list after `sound` and count positions from 0. `forall_atom` has a one-entry list. The function the kernel runs is the decider of the lesson. The axiom is the one behind `Classical.propDecidable` (lesson 05-06).

### 44-04-st hint 4
The protected answers are in `solutions/chapters/44-writing-tactics/exercises/04-st-what-the-reifier-read/ANSWERS.toml`, and the proof in `ReifierReadings.lean` in the same folder. The model answer for `NOTES.md` is `EXPLAIN.md` there.

### 44-04 check your explanation
**A good answer, for 44-04-ex2 (the `decide_prop` tactic):**

- *What I proved, and why the statement says what I meant:* "`p ∧ q → q ∧ p` and the four-atom chain, for all propositions. The statements are locked, so my tactic did not write them; it built `sound env f (Eq.refl true)`, and the kernel accepted that term only because `f.eval env` unfolds to each statement and `Formula.taut` computes to `true`."
- *Which hypothesis or definition, if changed, breaks it:* "If my reader used a fresh atom table for each subterm, or listed the atoms in another order, `f.eval env` would not be the goal and my check (or the kernel) would refuse. If `Formula.evalB` read `→` as `||` without the `!`, the decider would accept non-tautologies, and `sound` would no longer be provable."
- *What this proof does not establish:* "A constructive proof: every proof my tactic builds rests on `Classical.choice`, through `sound`, even for the chain, which has a proof with no axiom. It also says nothing about goals with `∨` or `¬`: my reader makes them atoms, so it refuses the true `p → p ∨ q`, and it proves `p ∨ q → p ∨ q` only because both sides are the same atom."

**A good answer, for 44-04-ex2m (the `mul_ac` tactic):**

- *What I proved:* "`a * (b * c) = c * (a * b)` for all natural numbers, by comparing the sorted lists of atom indices of the two sides and letting the kernel recompute them."
- *What breaks it:* "Two atom tables, if `reifySides` started its second reading from an empty table: each side's atoms would be numbered from 0, so `c * (a * b)` would read like `a * (b * c)`, and the proof would talk about the wrong numbers; my check would refuse it."
- *What it does not establish:* "Anything about sums or numerals: a `2` is an atom. The proof rests on `propext` only, because over `Nat` the comparison is a computation, not a classical decision."

**A weak answer:** "I called reify and taut and then sound, and the kernel said it was fine."

**Why it is weak:** it names calls, not the claim. It does not say why the kernel's acceptance means the statement holds (the check of `f.eval env` against the goal and the run of `taut`), and it says nothing about axioms or about goals the reader does not understand.

## 44-05 · Extending automation safely

### 44-05-ex1 hint 1
Write a program that `simp` calls on every `triple k` it meets. When `k` is a numeral, it answers with the numeral three times `k` and no proof; on anything else, it leaves the term alone. Then let `simp only` use it in the two proofs.

### 44-05-ex1 hint 2
The body has the shape of `reduceDouble` in `demos/Simprocs.lean`: check that the term is `triple` applied to one argument (`isAppOfArity`), read that argument (`appArg!`) and ask whether it is a numeral (`nat?`). A numeral gets the answer `Simp.Step.done` with the new numeral; every other case gets `Simp.Step.continue`.

### 44-05-ex1 hint 3
The first line of the body is `if e.isAppOfArity ``triple 1 then`, and the numeral is built by `mkNatLit (3 * k)`. Each proof is `simp only [reduceTriple]`. If the hidden check on `triple n` fails with a kernel error, your simproc answered for a term that is not a numeral: that branch must be `Simp.Step.continue`.

### 44-05-ex1 hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/05-ex1-a-simproc-for-triple/TripleSimproc.lean`.

### 44-05-ex2 hint 1
`grind` has the two lemmas in the file but no reason to use them. Tell it, for each lemma, which term in a goal should make it add an instance of that lemma.

### 44-05-ex2 hint 2
A pattern is a term built from the lemma's own variables, written after `=>` in `grind_pattern name => term`. It must mention every variable of the lemma, so that a match fixes all of them; `size s` alone is refused because it leaves `x` open. Read each lemma's left side: which term in a stack goal is the lemma about?

### 44-05-ex2 hint 3
For `size_push`, the pattern is the term the lemma rewrites: `size (push x s)`. `pop_push` is about `pop (push x s)` in the same way. Each proof GAP is then `grind`.

### 44-05-ex2 hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/05-ex2-patterns-for-a-stack/StackPatterns.lean`.

### 44-05-ex2m hint 1
`grind` knows nothing about `Divides` except what the file tells it. Tell it, for each of the two lemmas, which terms should make it add an instance of that lemma.

### 44-05-ex2m hint 2
`divides_trans` has three variables `a`, `b`, `c`, and no single term in it mentions all three: `Divides a b` misses `c`, and `Divides a c` misses `b`. A pattern of two terms, separated by a comma, fires only when both are present and fixes all three variables. For `divides_mul`, ask when its instance is useful: in `divides_mul_mul`, the goal mentions products, not `Divides a (a * k)`.

### 44-05-ex2m hint 3
`grind_pattern divides_trans => Divides a b, Divides b c`. For `divides_mul`, the pattern is the product `a * k`: then every product on the board yields a divisibility fact for transitivity to chain. Each proof GAP is `grind`.

### 44-05-ex2m hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/05-ex2m-patterns-for-divisibility/DividesPatterns.lean`.

### 44-05-st hint 1
Every answer is printed somewhere: in the doc comment above a `#guard_msgs`, which is the message Lean printed, or in the output of `./prove axioms` and `./prove check` on the demo. Read the lines; do not reason from what the proofs look like.

### 44-05-st hint 2
`#print axioms` prints either "depends on axioms: [...]" or "does not depend on any axioms". A theorem with `sorryAx` in its list had a goal admitted. A proof by reflection rests on what its soundness theorem rests on. For the kernel error, the number after the file name and the first colon is the line, and the next number is the column.

### 44-05-st hint 3
Run `./prove axioms` on `TacticTests.lean` and on `ReflectAxioms.lean`, and `./prove check` on `LyingSimproc.lean`. For the proof, both sides of `double 21 = 42` compute to the same numeral, so the term that proves an equation by computation works here.

### 44-05-st hint 4
The protected answers and the proof are under `solutions/chapters/44-writing-tactics/exercises/05-st-what-each-proof-rests-on/`.

### 44-05 check your explanation
**A good answer, for `reduceTriple` (44-05-ex1):**

- *What I proved, and why the statement says what I meant:* "`triple_7` and `triple_sum` say that `triple` of these numerals equals the numerals I expect. `simp only [reduceTriple]` proved them: my simproc replaced each `triple k` by the numeral `3 * k` with no proof, and `simp` closed the resulting equation of numerals. The step is a claim that the two sides compute to the same number; the kernel computed `triple 7` itself when it checked the theorem."
- *Which hypothesis or definition, if changed, breaks it:* "If `triple n` were defined as `n + n`, my simproc would still answer `21` for `triple 7`, the goal would close, and the kernel would refuse the theorem at its name, as it refused `double_21_lie`. My simproc's answer has to agree with the definition, and only the kernel checks that."
- *What this proof does not establish:* "That `reduceTriple` is right on numerals nobody used, or that it is harmless on terms that are not numerals. Each use is checked when it happens; the hidden checks tried a few more, including `triple n`."

**A good answer, for the patterns (44-05-ex2 or 44-05-ex2m):** "The locked theorems are facts about `push`, `pop` and `size` (or about `Divides`). `grind` proved them from the supplied lemmas once my patterns told it when to use each lemma; each lemma was proved by the course, and `grind` built the proof term, which the kernel checked. Changing `pop` to remove the last item would make `pop_push` false, and its supplied proof would fail. Not established: that my patterns keep `grind` fast in later proofs, since they fire in every later `grind` call of the file."

**A weak answer:** "My simproc (or my patterns) passed all the tests, so it is correct."

**Why it is weak:** the tests check the uses that ran. The kernel checked each finished theorem, not the simproc or the pattern as a program: a simproc can be wrong on an input nobody tried, and a pattern can be slow in a file nobody tested. The answer also does not say what the theorems state.

## Review, AI item and Mixed item

### 44-review hint 1
The pull request keeps the goal, the checker `Formula.taut` and the soundness theorem `sound`. It changes one thing: who establishes the side condition `taut n f = true`, the argument `sound` needs. The question is what the four theorems now rest on.

### 44-review hint 2
In `decide_prop`'s proof, the kernel accepts `Eq.refl true` for `taut n f = true` only after computing `taut` itself (lesson 44-04). The procedure behind `native_decide` runs compiled code instead and records its answer as a new axiom (lesson 12-05). `./prove axioms` on the file lists that axiom for each theorem; `sound` itself has only the standard three.

### 44-review hint 3
In region `s1`, drop the fresh metavariable `side` and the line that runs the native procedure, and pass `(← mkEqRefl (toExpr true))` as the last argument of `sound`, as `decide_prop` does; the tactic then leaves no goal, so `replaceMainGoal []`.

### 44-review hint 4
The fixed file is `solutions/chapters/44-writing-tactics/review/DecidePropFast.lean`, and a model review comment is in `solutions/chapters/44-writing-tactics/review/REVIEW-ANSWER.md`.

### 44-ai1 hint 1
Two separate questions: does every test pass, and is every test theorem proved? The message answers the first. The axiom list answers the second. Read each test's docstring too: where did the expected text come from?

### 44-ai1 hint 2
`#guard_msgs` passes when a command prints exactly the text in its docstring, here nothing; `(drop warning)` first throws every warning away. A goal closed by `goal.admit` prints only a warning, "declaration uses `sorry`" (lesson 44-05), so the test of an admitted theorem passes. `./prove axioms` shows which theorem rests on `sorryAx`. Look at that theorem's hypothesis: how many `∧` lie between it and the goal?

### 44-ai1 hint 3
Replace both `goal.admit` calls with `throwError m!"…{indentExpr …}"`. For the search, write a function that takes a proof `h` and the target: if the type of `h` is the target, return `h`; if it is a conjunction, try the same function on `And.left h` (built with `mkAppM`), then on `And.right h`. Give it fuel, a `Nat` it counts down, so that the recursion is structural. `findProof` then calls it on each hypothesis.

### 44-ai1 hint 4
The full solution is `solutions/chapters/44-writing-tactics/ai/1-tactic-that-lies/PropClose.lean`, and the verdict with its evidence is `solutions/chapters/44-writing-tactics/ai/1-tactic-that-lies/ANSWER.md`.

### 44-ai1 review rubric
**A complete review has these three parts.** If one is missing, reread lesson 44-05 (testing tactics) and lesson 44-03 (error messages that help), then rewrite that part.

1. The verdict, with evidence: flawed. The file elaborates with no error, but `./prove axioms` shows `sorryAx` under `nested`, because the tactic admits the goal it cannot close; the other four theorems are proved.
2. What the tests checked and missed: each test requires that its theorem print nothing once warnings are dropped, and the only sign of an admitted goal is a warning; so "all five pass" is true and says nothing about whether `nested` is proved. The cause of the admission is named: the tactic looks only one `∧` deep.
3. What a test should check instead, and what the tactic should do: test each use with `#print axioms` under `#guard_msgs`, with the expected axiom list written by hand, read every pinned text before accepting it, and make the tactic fail with a message that shows the goal rather than admit it.

**A weak review:** "The tactic is not robust enough for nested conjunctions. I would add more tests."

**Why it is weak:** it gives no evidence (no axiom list), it misses that the tactic hides its failures rather than reporting them, and more tests of the same kind would all pass too, since each drops the warning that would show an admitted goal.

### 44-mx hint 1
A closed statement with a `Decidable` instance can be settled by computing `decide` on it. The tactic computes it once itself, to decide whether to try and what to say, and builds a proof term in which the kernel computes it again.

### 44-mx hint 2
`Lean.Meta.mkDecide p` gives the term `decide p` with its instance; the instance is that term's last argument. `whnf` computes the term to a head constructor, if it can, at the transparency you choose: default transparency unfolds ordinary definitions such as `double`, reducible transparency does not (lesson 41-04). The proof term is `of_decide_eq_true` applied to the statement, the instance, and `Eq.refl true` (lesson 10-02).

### 44-mx hint 3
Start with `let d ← mkDecide target`, then `match ← withTransparency TransparencyMode.default (whnf d) with`, with the alternatives `Expr.const ``Bool.true _`, `Expr.const ``Bool.false _` and `_`. In the first, the proof is `mkApp3 (mkConst ``of_decide_eq_true) target d.appArg! (← mkEqRefl (toExpr true))`; check its type with `isDefEq` before you assign it.

### 44-mx hint 4
The full solution is `solutions/chapters/44-writing-tactics/exercises/mx-kernel-decide/KernelDecide.lean`, with `EXPLAIN.md` beside it.

## Gate 44 and its twin

### 44-gate hint 1
`sum_norm` reads the two sides of an equation between sums, decides whether they are the same sum after reordering the atoms and adding up the numerals, and if so closes the goal with a proof term the kernel checks. Everything it needs to know about a side is in the side itself.

### 44-gate hint 2
Reflection, as in lesson 44-04, has four parts: a reifier that reads a `Nat` term as a `SumTerm` (`HAdd.hAdd` with six arguments is `add`; a numeral, which `Expr.nat?` recognizes, is `num`; anything else an atom, numbered through a table of atoms compared with `isDefEq`); a normal form computed by a function (the sum of the numerals, and the atoms' indices in increasing order); a `Bool` check that compares the normal forms of the two sides; and a soundness theorem, "if the check says `true`, the two `denote`s are equal". The tactic reifies both sides with one table, runs the check, and applies the soundness theorem to the table as a list, the two terms (`toExpr`) and `Eq.refl true`.

### 44-gate hint 3
Write the sorted atom list with an insertion function on `List Nat` and a merge that inserts the indices of one list into the other, both by structural recursion, so that the kernel can compute them. Prove two lemmas about the sum of an atom list's values: inserting an index adds its value, and merging two lists adds their sums (`by_cases` on the comparison, then `simp` and `omega`). Then `denote ρ t = numPart t + atomSum ρ (atomPart t)` by structural recursion on `t`, and the soundness theorem is `simp` on the check followed by two rewrites with it. In the tactic, match the goal as `Expr.app (Expr.app (Expr.app (Expr.const ``Eq _) (Expr.const ``Nat [])) lhs) rhs`, start with `withMainContext`, and check the proof's type with `isDefEq` before you assign it. An unknown free variable in a hidden check means the tactic read the goal outside `withMainContext`. `partial` is refused: recurse on constructors, or give a function a `fuel` argument.

### 44-gate hint 4
The reference solution is `solutions/chapters/44-writing-tactics/gate/SumNorm.lean`. Before you open it, run `./prove check --gate 44` and read which check and which theorem the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 44-gate paper rubric
**A complete answer contains these five parts.** Part 1 answers question 1 of `gate/PAPER.md`, parts 2 and 3 answer question 2, and parts 4 and 5 answer question 3. If one is missing, reread lesson 44-04 (proof by reflection) and lesson 08-03 (structural induction), then rewrite that part.

1. The merge lemma, by induction on the first list `L` with `M` fixed (for the merge that inserts the indices of `L` into `M`). For `L = []`, `merge [] M = M`, and `V(M) = 0 + V(M)`. For `L = i :: L'`, `merge L M = insert i (merge L' M)`; a separate induction shows that inserting `i` anywhere in a list adds `ρ.getD i 0` to its sum; so `V(merge L M) = ρ.getD i 0 + V(merge L' M) = ρ.getD i 0 + V(L') + V(M) = V(L) + V(M)`, by the induction hypothesis and associativity of `+`. The insertion lemma needs commutativity too (the new index lands after some others). Sortedness is not needed: the lemma holds for any two lists, because a sum does not depend on order. Sortedness matters for the other direction (part 4).
2. The soundness of the normal form, all three cases. `atom i`: the value is `ρ.getD i 0`, the numeral part is 0 and the atom list is `[i]`, whose value is `ρ.getD i 0`. `num n`: the value is `n`, the numeral part `n`, the atom list empty. `add a b`: the value is `denote a + denote b`; by the two induction hypotheses this is `N(a) + V(A(a)) + N(b) + V(A(b))`; part 1 turns `V(A(a)) + V(A(b))` into `V(merge A(a) A(b)) = V(A(add a b))`, and `N(a) + N(b) = N(add a b)`; rearranging uses commutativity and associativity.
3. From the lemma to the tactic: if `N(a) = N(b)` and `A(a) = A(b)`, then `denote ρ a = N(a) + V(A(a)) = N(b) + V(A(b)) = denote ρ b` for every `ρ`, which is the soundness theorem. The kernel checks `Eq.refl true` as a proof that the `Bool` check on the two concrete terms equals `true` by computing the numeral parts, the merges and the comparison itself; the term never mentions the atoms' values, so one computation covers every `ρ`, and `denote` applied to the table computes back to the two sides of the goal.
4. Completeness: two sides equal after reordering contain the same atoms the same number of times and numerals with the same sum; sorting turns two lists with the same entries, counted with multiplicity, into the same list, so the atom lists are equal, and the check answers `true`. This needs that insertion keeps a list sorted and that a sorted list is determined by its entries.
5. A true equation outside the family, with the reason: for example `x + x = 2 * x` (a product is an atom, so the right side is one atom and the left two), or `double x = x + x` with `double x := x + x` (the reader does not unfold `double x`, so the left side is one atom and the right side two), or `x + 1 = Nat.succ x`. The design decision named: atoms are anything that is not written as `+` or a numeral; the reader does not unfold them, and it identifies two atoms only when `isDefEq` does.

**A weak answer:** "By induction on `t`, every case is easy. Sorting does not change a sum, so the normal forms are equal exactly when the sums are equal."

**Why it is weak:** it writes no case, never states the merge lemma or where it is used, and "exactly when" claims both directions without proving either; it also says nothing about what the kernel computes.

### 44-gate-twin hint 1
`append_norm` reads the two sides of an equation between lists, decides whether they are the same list after regrouping and dropping `[]`, and if so closes the goal with a proof term the kernel checks.

### 44-gate-twin hint 2
The same four parts as the gate: a reifier (`HAppend.hAppend` with six arguments is `app`; `List.nil` applied to its type is `nil`; `List.cons a` applied to `List.nil` is `single`, with `a` numbered in a second table; anything else of type `List Nat` an atom); a normal form; a `Bool` check; a soundness theorem. Here the normal form keeps the order: `++` is associative but not commutative.

### 44-gate-twin hint 3
The normal form can be the list of pieces, `List ListTerm`, built by structural recursion (`nil` gives `[]`, `app a b` gives the pieces of `a` then those of `b`, every other constructor gives itself); `ListTerm` derives `DecidableEq`, so `==` compares two such lists. Soundness: `denote t = (pieces t).flatMap denote`, by structural recursion on `t` with `simp` and `List.flatMap_append`. The reifier's state is a pair of tables, `StateT (Array Expr × Array Expr) MetaM`. An unknown free variable in a hidden check means the tactic read the goal outside `withMainContext`.

### 44-gate-twin hint 4
The reference solution is `solutions/chapters/44-writing-tactics/gate/twin/AppendNorm.lean`. Run `./prove check --gate 44 --twin` first and read which check the report names.

### 44-gate-twin paper rubric
**A complete answer contains these five parts.** Part 1 answers question 1 of `gate/twin/PAPER.md`, parts 2 and 3 answer question 2, and parts 4 and 5 answer question 3. If one is missing, reread lesson 44-04 and lesson 08-03, then rewrite that part.

1. Joining distributes, by induction on `L`: `J([] ++ M) = J(M) = [] ++ J(M)`; `J((p :: L') ++ M) = denote p ++ J(L' ++ M) = denote p ++ (J(L') ++ J(M)) = (denote p ++ J(L')) ++ J(M) = J(p :: L') ++ J(M)`, by the induction hypothesis and associativity of `++`.
2. Soundness, all four cases: an atom and a one-element list are their own single piece, and joining one piece gives that piece's list (`l ++ [] = l`); `nil` has no pieces and stands for `[]`; for `app a b`, `denote = denote a ++ denote b = J(P(a)) ++ J(P(b))` by the induction hypotheses, `= J(P(a) ++ P(b)) = J(P(app a b))` by part 1.
3. From the lemma to the tactic: equal pieces give equal joins, hence equal lists, under every assignment. The kernel computes the pieces of the two concrete terms and compares them, then unfolds `denote` on the tables to the two sides of the goal.
4. Completeness: two sides that are equal after regrouping and dropping `[]` have the same sequence of atoms and one-element lists, which is exactly the list of pieces, so the check answers `true`.
5. A true equation outside the family, with the reason: for example `[a] ++ [b] = [a, b]` (a two-element list is an atom) or `xs.reverse.reverse = xs` (the two atoms are not definitionally equal, and the reader proves nothing about `reverse`). The comparison with the gate: the gate also sorts its atoms, which is sound because `+` is commutative; sorting pieces would be wrong, because `xs ++ ys` and `ys ++ xs` are different lists in general; there is no counterpart of adding numerals either.

**A weak answer:** "Appending is associative and `[]` is neutral, so flattening is correct."

**Why it is weak:** it names the two laws but proves nothing: no induction, no case for `app`, no statement of what joining the pieces means, and nothing about what the tactic leaves out.
