<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 08 · Induction is recursion that returns a proof

Four hints for every exercise, the Mixed item, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape to induct on (a number, a list, a tree, a proof) and what each case must show, or the variable to keep general.
- **Hint 3** gives the first line, or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 08-01 · Dominoes and the recursion mirror

### 08-01-ex1 hint 1
The step case asks: if `triple k` is `3 * k`, then `triple (k + 1)` is `3 * (k + 1)`. The hypothesis `ih` is the first half; the goal is the second.

### 08-01-ex1 hint 2
The goal mentions `triple (k + 1)`, and `ih` mentions `triple k`. Open the definition once with `rw [triple]`, so the goal mentions `triple k`. Then `ih` applies, and what is left is linear arithmetic.

### 08-01-ex1 hint 3
The first line is `rw [triple]`. The next is `rw [ih]`, and `omega` finishes.

### 08-01-ex1 hint 4
The full solution is `solutions/chapters/08-induction/exercises/01-ex1-triple-by-induction/Triple.lean`.

### 08-01-ex2 hint 1
`n + 1 ≤ capacity n` for every `n`: a buffer that has grown `n` times has room for at least `n + 1` items.

### 08-01-ex2 hint 2
Induct on `n`, with one case per constructor of `Nat`: `zero`, and `succ k ih`. The zero case has no variable in it, so a tactic that computes closed claims settles it. In the step case open `capacity` once, as the model opens `double`. Then `ih` is an inequality, so `rw [ih]` has nothing to rewrite with; ask which tactic reads hypotheses from the context (lesson 07-05).

### 08-01-ex2 hint 3
The zero case is `| zero => decide`. The step case is `| succ k ih =>`, then `rw [capacity]`, then `omega`, which uses `ih`.

### 08-01-ex2 hint 4
The full solution is `solutions/chapters/08-induction/exercises/01-ex2-buffer-room/Capacity.lean`.

### 08-01-ex2m hint 1
Adding `n` to `m + 1` gives one more than adding `n` to `m`, for every `m` and `n`.

### 08-01-ex2m hint 2
Induct on `n`, the number on the right of `+`, because that is the number `+` takes apart; `m` stays fixed. The zero case computes. In the step case the goal has `k + 1` on the right of both sums, and each sum computes one line: `a + (k + 1)` is `(a + k) + 1`. Write that form with `show`, then `ih` applies.

### 08-01-ex2m hint 3
On the right, the sum inside the brackets computes: `(m + (k + 1)) + 1` becomes `(m + k + 1) + 1`. So the step case starts `show (m + 1 + k) + 1 = (m + k + 1) + 1`, and `rw [ih]` finishes it.

### 08-01-ex2m hint 4
The full solution is `solutions/chapters/08-induction/exercises/01-ex2m-successor-on-the-left/SuccAdd.lean`.

### 08-01-st hint 1
The teammate's step case asks for `seats (k + 1) = 4 * (k + 1) + 2`, and its first line, `rw [ih]`, was refused. The questions are which term `rw` looked for, and what has to happen before the goal contains it.

### 08-01-st hint 2
`rw [ih]` looks for the left side of `ih` in the goal; the message names it after "the pattern". The goal mentions `seats (k + 1)` instead. The line of `seats` for `n + 1` says what `seats (k + 1)` is, and opening it with `rw` makes the pattern appear.

### 08-01-st hint 3
The pattern is `seats k`, and the definition to open first is `seats`. The step case is three lines: `rw [seats]`, `rw [ih]`, `omega`.

### 08-01-st hint 4
The full solution is `solutions/chapters/08-induction/exercises/01-st-rewrite-before-opening/EarlyRewrite.lean`, with `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 08-01 check your explanation
**A good answer, for 08-01-ex2 (room in a growing buffer):**

- *What I proved, and why the statement says what I meant:* "For every number of growths `n`, the buffer has room for at least `n + 1` items. The statement quantifies over every `n`, not the ones a test tried, and `capacity` is the room one growth at a time, so the bound is about the room."
- *Which hypothesis or definition, if changed, breaks it:* "The step needs the induction hypothesis: `omega` uses it, because `ih` is an inequality that `rw` cannot rewrite with, and without it, as with `cases`, `capacity k` is an unknown number. If the buffer started with no room, the base case would fail."
- *What this proof does not establish:* "Anything about real memory or allocation; it counts room in a model. It is about `Nat`, so it says nothing about a size that overflows."

**A good answer, for 08-01-ex2m (successor on the left):**

- *What I proved:* "`(m + 1) + n = (m + n) + 1` for every `m` and `n`, by induction on `n`, from the two lines that define `+`."
- *What breaks it:* "Inducting on `m` instead: `+` takes apart its right number, so the cases on `m` do not compute. Without the hypothesis the step is stuck at `m + 1 + k`."
- *What it does not establish:* "Commutativity itself, which needs this lemma and one more induction. It is about `Nat` only."

**A weak answer:** "Induction worked: the base case was `rfl` and the step used `ih`."

**Why it is weak:** it describes the tactics, not the claim. It never says what the statement covers, what the hypothesis is, or what the proof leaves out.

## 08-02 · Nat and List in the same lesson

### 08-02-ex1 hint 1
In the `node` case the tree is `Tree.node v l r`. Show that mirroring it keeps the sum of its values, knowing (`ihl`) that mirroring `l` keeps the sum of `l`'s values, and (`ihr`) the same for `r`.

### 08-02-ex1 hint 2
The recipe of the lesson: open the definitions until the goal mentions what the hypotheses mention, then use the hypotheses. Here `mirror` opens once, and `total` opens once on each side; then both hypotheses rewrite, and what is left is the same sum in another order.

### 08-02-ex1 hint 3
The node case is `rw [mirror, total, total, ihl, ihr]`, then `omega`.

### 08-02-ex1 hint 4
The full solution is `solutions/chapters/08-induction/exercises/02-ex1-mirror-keeps-the-sum/MirrorSum.lean`.

### 08-02-ex2 hint 1
`map f xs` has one element for each element of `xs`. Show that its length equals the length of `xs`, for every list `xs`.

### 08-02-ex2 hint 2
`map` takes apart its list argument, so induct on `xs`: one case for `[]`, one for `x :: rest` with a hypothesis about `rest`. In each case, open `map` and then `length` with `rw`, as the model opens `append` and `length`, until the goal mentions `length (map f rest)`, which `ih` is about. In the `nil` case open `length` on both sides too (`rw [map, length, length]`): the two `[]` are lists of different types, a `List β` and a `List α`, so a goal printed `length [] = length []` is not one term twice, and `rw` does not close it until both sides are `0`.

### 08-02-ex2 hint 3
The first line is `induction xs with`. In the `cons` case, the rewrite list starts with `map`, then `length` twice, then `ih`.

### 08-02-ex2 hint 4
The full solution is `solutions/chapters/08-induction/exercises/02-ex2-length-of-map/LengthMap.lean`.

### 08-02-ex2m hint 1
Show that every `n` is three times some number, plus 0, 1 or 2. In the step, you know this for `m` and must show it for `m + 1`.

### 08-02-ex2m hint 2
Induct on `n`, as the model does. In the step, the hypothesis is an `∃` around an "or" with three sides: take it apart with `obtain` and a pattern with two bars, one name per case. In each case, name the witness for `m + 1` with `exists`, choose the side of the "or" (the middle side is `right` then `left`), and let `omega` check it.

### 08-02-ex2m hint 3
The step starts with `obtain ⟨k, hk | hk | hk⟩ := ih`. The witness is `k` in the first two cases and `k + 1` in the last one.

### 08-02-ex2m hint 4
The full solution is `solutions/chapters/08-induction/exercises/02-ex2m-remainders-mod-three/ModThree.lean`.

### 08-02-st hint 1
`omega` printed a list of letters after `where`. Each letter stands for a term it treats as an unknown number. Find the term that is the left side of the `cons` goal: `sumList` of the doubled list `x :: rest`.

### 08-02-st hint 2
`ih` is about `doubleAll rest`; the goal is about `doubleAll (x :: rest)`. Which definition, opened by one equation, turns the goal's term into one that contains `doubleAll rest`? For the proof: open that definition, then `sumList` twice, then use `ih`.

### 08-02-st hint 3
The letter is the one whose term starts with `sumList (doubleAll`. The proof's first line is `rw [doubleAll, sumList, sumList, ih]`.

### 08-02-st hint 4
The full solution is `solutions/chapters/08-induction/exercises/02-st-what-omega-saw/OmegaSaw.lean`, with the answers in `ANSWERS.toml` and a model explanation in `EXPLAIN.md`, all in the same folder.

### 08-02-ex3 hint 1
Prove the formula for every `n`: the first `n` odd numbers add up to `n * n`. In the step you know it for `k` and must show it for `k + 1`.

### 08-02-ex3 hint 2
Induct on `n`, and open the definition once in the step, so that the goal mentions what `ih` mentions; rewrite with `ih`. The product that remains needs `Nat.add_mul` (`(n + m) * k = n * k + m * k`) and `Nat.mul_add` (`n * (m + k) = n * m + n * k`), as in the proof of `sumTo_formula` in the lesson's fold "The opening claim, closed". Multiply out until `k * k` is the only product, then `omega`. `rw` rewrites the first place where a fact fits, which may not be the one you meant: give the fact explicit arguments to aim it, as in `rw [Nat.mul_add k k 1]` (lesson 07-02), and look at the goal after each rule.

### 08-02-ex3 hint 3
The step starts `rw [sumOdd, ih]`. Then `Nat.add_mul` splits `(k + 1) * (k + 1)` into `k * (k + 1) + 1 * (k + 1)`, and `Nat.mul_add` twice multiplies out what is left.

### 08-02-ex3 hint 4
The full solution is `solutions/chapters/08-induction/exercises/02-ex3-odd-squares/OddSquares.lean`.

### 08-02 check your explanation
**A good answer, for 08-02-ex2 (the length of a map):**

- *What I proved, and why the statement says what I meant:* "For every function `f` and every list `xs`, `map f xs` has as many elements as `xs`. The statement quantifies over every list, so it covers inputs no test tried, and it is about this file's `map` and `length`."
- *Which hypothesis or definition, if changed, breaks it:* "A `map` that dropped an element in its `cons` row, or added one, would break the `cons` case: `ih` would no longer make the two lengths meet."
- *What this proof does not establish:* "Anything about Lean's `List.map`, about what `f` computes, or about running time."

**A good answer, for 08-02-ex2m (remainders mod three):**

- *What I proved:* "Every natural number is `3k`, `3k + 1` or `3k + 2` for some `k`, by induction on the number."
- *What breaks it:* "Dropping the alternative `3k + 2` from the statement: the case `m = 3k + 1` then has no side to go to."
- *What it does not establish:* "Anything about Lean's `%`, or that the three alternatives exclude each other; the statement only says that one holds."

**A weak answer:** "I used induction and omega and it worked."

**Why it is weak:** it names tactics, not the claim; it does not say what each case assumed (the hypothesis about `rest`, or the witness for `m`), and it says nothing about what the proof leaves out.

## 08-03 · Trees: one hypothesis per child

### 08-03-ex1 hint 1
Take a node `Tree.node v l r`, mirror it, and mirror the result. You must show that you get the same node back. You may assume it already works for `l` (that is `ihl`) and for `r` (that is `ihr`).

### 08-03-ex1 hint 2
The goal has `mirror` applied twice to a node. Open the outer definition step by step with `rw [mirror]`: each use rewrites one `mirror` of a node with its defining equation. Once the goal holds `mirror (mirror l)` and `mirror (mirror r)`, the two hypotheses rewrite them. Use both.

### 08-03-ex1 hint 3
The line starts `rw [mirror, mirror, …]` and goes on with the two hypotheses.

### 08-03-ex1 hint 4
The full solution is `solutions/chapters/08-induction/exercises/03-ex1-mirror-twice/MirrorTwice.lean`.

### 08-03-ex2 hint 1
Mirroring a tree swaps left and right everywhere, and the longest path down stays as long as it was. Prove `depth (mirror t) = depth t` for every tree `t`.

### 08-03-ex2 hint 2
The statement is about a tree, so the proof is an induction on `t` with a `leaf` case and a `node` case, as in `size_mirror`. Copy the model's shape and change what changed: the node case opens `mirror` once and `depth` once on each side, then rewrites with both hypotheses. `omega` handles `max`.

### 08-03-ex2 hint 3
After `induction t with`, the leaf case is `| leaf => rfl`, and the node case is `| node v l r ihl ihr =>` followed by `rw [mirror, depth, depth, ihl, ihr]`.

### 08-03-ex2 hint 4
The full solution is `solutions/chapters/08-induction/exercises/03-ex2-depth-of-a-mirror/DepthMirror.lean`.

### 08-03-ex2m hint 1
Show that the number of nodes on the longest path down is at most the number of nodes of the whole tree, for every tree `t`.

### 08-03-ex2m hint 2
An induction on `t`, as in `leaves_eq`. The leaf case is a claim about two particular numbers: `decide` settles it, `rfl` does not, because it is not an equation. In the node case `ihl` and `ihr` are inequalities, and `rw` cannot rewrite with an inequality. Open `depth` and `size` in the goal and let `omega` read both hypotheses from the context.

### 08-03-ex2m hint 3
After `induction t with`, the leaf case is `| leaf => decide`, and the node case is `| node v l r ihl ihr =>` followed by `rw [depth, size]`.

### 08-03-ex2m hint 4
The full solution is `solutions/chapters/08-induction/exercises/03-ex2m-depth-at-most-size/DepthSize.lean`.

### 08-03-st hint 1
In the teammate's run, read the goal under `case node`: which hypothesis's left side still appears in it?

### 08-03-st hint 2
`ihl` says `size (mirror l) = size l` and `ihr` says `size (mirror r) = size r`. The `rw` line names one of them. The term of the goal that the other one would rewrite is your second answer, written exactly as Lean prints it, with its parentheses.

### 08-03-st hint 3
The answers are a hypothesis name and a term of the form `size (mirror …)`. The proof is the teammate's `rw` line with the missing name added, followed by `omega`.

### 08-03-st hint 4
The protected answers are `solutions/chapters/08-induction/exercises/03-st-one-child-forgotten/ANSWERS.toml`; the full proof is `OneChild.lean` in the same folder, and `EXPLAIN.md` there explains both.

### 08-03-ex3 hint 1
Two theorems. The first says that one rule, applied at the root of an expression, keeps its value. The second says that applying any such rule at every node, children first, keeps the value of the whole expression.

### 08-03-ex3 hint 2
For `eval_distribStep`, follow the rows of `distribStep`: `cases e`, and in the `mul` case `cases` on the right operand. Where `distribStep` returns its input, both sides compute to the same number (lesson 07-01). In the one row that rewrites, a `show` line restates the goal with `.eval` of the parts, and a library equation that multiplies out a product of a sum on the right finishes (lesson 07-02). For `eval_simplify`, induct on `e` (lesson 08-03); in each case open `simplify`, then use `hstep`, then open `Expr.eval`, then the hypotheses of the children.

### 08-03-ex3 hint 3
`eval_distribStep`: the rewriting case is `show a.eval * b.eval + a.eval * c.eval = a.eval * (b.eval + c.eval)` then `rw [Nat.mul_add]`; the other four are `rfl`. `eval_simplify`: the `num` case is `rw [simplify, hstep]`; the `add` and `mul` cases are `rw [simplify, hstep, Expr.eval, Expr.eval, iha, ihb]`.

### 08-03-ex3 hint 4
The full solution is `solutions/chapters/08-induction/exercises/03-ex3-a-sound-optimiser-pass/SoundPass.lean`, with a model explanation in `EXPLAIN.md` beside it.

### 08-03 check your explanation
**A good answer, for 08-03-ex2 (depth of a mirror):**

- *What I proved, and why the statement says what I meant:* "For every binary tree, the mirrored tree has the same depth. The statement quantifies over every `t : Tree`, so it covers trees of any shape, not only the ones I tested; `depth` counts the nodes on the longest path down, which is what I mean by depth."
- *Which hypothesis or definition, if changed, breaks it:* "The node case needs both `ihl` and `ihr`, one per subtree. If `mirror` swapped the subtrees at the top only and left the children alone, the theorem would still hold for depth, so it does not pin down `mirror`; if `depth` took the left subtree only instead of the `max`, it would be false."
- *What this proof does not establish:* "Anything about a real UI or folder tree: it is about this file's `Tree`. It says nothing about the values in the nodes."

**A good answer, for 08-03-ex2m (depth at most size):**

- *What I proved:* "Every binary tree has depth at most its number of nodes, by induction: the empty tree has both zero, and a node adds one to each, with the depth taking the deeper subtree."
- *What breaks it:* "The node case needs both hypotheses, because either subtree may be the deeper one. If `size` did not count the node itself, the claim would fail for a single node."
- *What it does not establish:* "That trees are balanced, or any bound on the depth from below: a chain of nodes reaches the bound, and a balanced tree is much shallower."

**A weak answer:** "It proves depth_mirror by induction on t."

**Why it is weak:** it names the method, not the claim; it does not say why the node case has two hypotheses or which definition the result depends on, and it says nothing about what the proof leaves out.

## 08-04 · When the hypothesis is too weak

### 08-04-ex1 hint 1
The fast reverse moves `x`, then the rest of the list, onto the accumulator. Show that the result is as long as `x :: rest` and `acc` together, using `ih`, which holds for every accumulator.

### 08-04-ex1 hint 2
The goal mentions `revAcc (x :: rest) acc`: open it with `rw [revAcc]` (the "open the definition" move of 08-02). The recursive call then has the accumulator `x :: acc`, and `ih` starts with `∀ (acc : List α)`, so `rw [ih]` can use it at `x :: acc`. Then open each `length` of a list built with `::`, and hand the linear goal to `omega`.

### 08-04-ex1 hint 3
`rw [revAcc, ih, length, length]`, then `omega`.

### 08-04-ex1 hint 4
The full solution is `solutions/chapters/08-induction/exercises/04-ex1-length-of-the-fast-reverse/RevAccLength.lean`. Compare it with the `cons` case of `revAcc_eq` in `examples/RevAcc.lean`: the same `rw [revAcc]` and `rw [ih]`, then a different finish.

### 08-04-ex2 hint 1
Reversing `xs` and then `ys` onto `acc` gives the same list as reversing `append xs ys` onto `acc`, for every three lists.

### 08-04-ex2 hint 2
`append xs ys` takes `xs` apart, so induct on `xs`. `revAcc` changes its accumulator in the recursive call, so keep `acc` general: generalize it in the induction (figure I22 in 08-04). In each case, open `append` and `revAcc` with `rw` until the goal closes or `ih` fits it.

### 08-04-ex2 hint 3
Start with `induction xs generalizing acc with`. The `nil` case is `rw [append, revAcc]`; the `cons` case opens `append` once and `revAcc` twice before `ih`.

### 08-04-ex2 hint 4
The full solution is `solutions/chapters/08-induction/exercises/04-ex2-reverse-two-chunks/RevAccAppend.lean`.

### 08-04-ex2m hint 1
`climb_eq`: from any two starting values, `n` rounds add `3 * n` to their sum. `climb_zero`: from 0 and 0, the sum after `n` rounds is `3 * n`.

### 08-04-ex2m hint 2
Read the second line of `climb`: the call shrinks `n`, and it changes both counters, `a` to `a + 1` and `b` to `b + 2`. Induct on `n`, and keep every argument that changes general, as `prog_eq` keeps `a`. Each case then opens `climb`; the step uses `ih` before `omega`. For `climb_zero`, rewrite with the general theorem instead of starting a new induction.

### 08-04-ex2m hint 3
`climb_eq` starts `induction n generalizing a b with`. Generalizing only one of them leaves `ih` about the starting value of the other, and the step is stuck. `climb_zero` starts `rw [climb_eq]`.

### 08-04-ex2m hint 4
The full solution is `solutions/chapters/08-induction/exercises/04-ex2m-two-counters/TwoCounters.lean`.

### 08-04-st hint 1
In the demo, follow where `acc` lives after each line: under the `∀` in the goal, or in the context. For your proof: for every `n` and every accumulator, the loop ends at `sumTo n + acc`.

### 08-04-st hint 2
An induction proves the goal as it stands. A variable in the context stays fixed in the hypothesis; a variable under a `∀` in the goal stays general. In the demo's `succ` case, compare `ih` with the goal after `rw [sumLoop, sumTo]`: which accumulator does each mention? In your proof, run the induction while `acc` is still in the goal.

### 08-04-st hint 3
The weak line is the first one, `intro acc`. The statement is true. Your proof starts `induction n with`, and each case starts `intro acc`.

### 08-04-st hint 4
The full solution is `solutions/chapters/08-induction/exercises/04-st-the-early-intro/EarlyIntro.lean`; the protected answers are `ANSWERS.toml` in the same folder, and the model answer for `NOTES.md` is its `EXPLAIN.md`.

### 08-04 check your explanation
**A good answer, for 08-04-ex2 (reverse two chunks):**

- *What I proved, and why the statement says what I meant:* "For all lists `xs` and `ys` and every accumulator `acc`, `revAcc (append xs ys) acc = revAcc ys (revAcc xs acc)`: streaming two chunks through the fast reverse gives the same list as one pass over their join. The statement holds for every `acc`, so it covers the empty accumulator the program starts with, and the proof needed that generality: in the step, `ih` is used at `x :: acc`."
- *Which hypothesis or definition, if changed, breaks it:* "If `append` put the elements of `ys` before those of `xs`, the chunks would arrive in the wrong order, and the claim would fail at `xs = [1]`, `ys = [2]`. And the proof, not the claim, breaks without `generalizing acc`: the step is stuck."
- *What this proof does not establish:* "Anything about Lean's own `++` or list reverse, or about speed and memory; it relates this file's functions only."

**A good answer, for 08-04-ex2m (two counters):**

- *What I proved:* "`climb n a b = a + b + 3 * n` for every `n` and every starting pair, and so `climb n 0 0 = 3 * n`. The general version was needed, because the call changes both counters before it recurses; the induction had to keep both general."
- *What breaks it:* "If a round added 2 to the first counter as well, the claim would fail at `n = 1`: the sum would grow by 4, not 3."
- *What it does not establish:* "Anything about counters with a largest value; `Nat` never overflows. It trusts the definition of `climb` as written."

**A weak answer:** "I used induction with generalizing and then omega, and it worked."

**Why it is weak:** it names tactics, not the claim; it does not say why `acc` had to stay general, and it says nothing about what the theorem leaves out.

## 08-05 · Strong and functional induction

### 08-05-ex1 hint 1
A payment under 100 costs 5. In the second and third cases the goal asks for `10 = 5` or `20 = 5`, which is false; you have to show that the case cannot happen.

### 08-05-ex1 hint 2
Read the hypotheses above the goal, not only the goal. `fun_cases` put the condition of the branch there, with a dagger name: in the second case "the amount is not below 100". The hypothesis `h` says it is below 100. Two hypotheses that contradict each other close any goal, and the tactic that sees linear facts about numbers in the context finds this one.

### 08-05-ex1 hint 3
Each GAP is one line: `omega`.

### 08-05-ex1 hint 4
The full solution is `solutions/chapters/08-induction/exercises/05-ex1-fee-tiers/FeeTiers.lean`.

### 08-05-ex2 hint 1
Take the pairs off a list and count what is left: nothing, or one element. So the length is at most twice the number of pairs, plus one.

### 08-05-ex2 hint 2
Plain induction on `xs` gives a hypothesis about the list one element shorter, but `pairs` calls itself on the list two elements shorter. Follow the function instead, as `pairs_le` does: one case per equation of `pairs`, and in the third a hypothesis about `rest`. In each case open `length` with `rw`, then finish the arithmetic.

### 08-05-ex2 hint 3
The first line is `fun_induction pairs xs with`. The alternatives are `| case1 =>`, `| case2 x =>` and `| case3 x y rest ih =>`, the names of the `case` blocks of `pairs_le` with `case` replaced by `|`. Each body is the body of the matching block.

### 08-05-ex2 hint 4
The full solution is `solutions/chapters/08-induction/exercises/05-ex2-at-most-one-left-over/PairsTight.lean`.

### 08-05-ex2m hint 1
Every amount from 12 on is a sum of 4s and 5s. On paper: 12, 13, 14 and 15 each by hand, and every larger amount is one 4 more than an amount four below.

### 08-05-ex2m hint 2
Use strong induction, as `postage` does: the hypothesis is about every smaller amount. Choose the step: take one 4 off and ask the hypothesis about `n - 4`. That needs `12 ≤ n - 4`, so every amount below 16 goes to the hand-made branch. Split it with `by_cases`, then list the amounts and give stamps for each.

### 08-05-ex2m hint 3
The first lines are `induction n using Nat.strongRecOn with` and `| ind n ih =>`, then `by_cases hn : n ≤ 15`. In the small branch, `have h4 : n = 12 ∨ n = 13 ∨ n = 14 ∨ n = 15 := by omega` and one `rcases` give the four amounts; the stamps are 4 + 4 + 4, 4 + 4 + 5, 4 + 5 + 5 and 5 + 5 + 5.

### 08-05-ex2m hint 4
The full solution is `solutions/chapters/08-induction/exercises/05-ex2m-stamps-of-four-and-five/Stamps45.lean`.

### 08-05-st hint 1
`omega` could not finish the step case. It lists the terms it could not look inside as letters, then a `where` table: each letter and the term it stands for. One `thirds` term is about `k`, another about `k + 1`.

### 08-05-st hint 2
For `ANSWERS.toml`: the induction hypothesis `ih` is about the number one below `k + 1`; find the `thirds` term of that number in the `where` table, and write its letter. The goal is about `thirds (k + 1)`. For the proof: the hypothesis must be about the number that `thirds` calls itself on, three back, so follow the function.

### 08-05-st hint 3
The first line of the proof is `fun_induction thirds n with`, which gives one case per line of `thirds`, as `fun_induction pairs xs` does in `examples/PairsFun.lean`. Read each case's goal; `omega` closes each.

### 08-05-st hint 4
The full solution is `solutions/chapters/08-induction/exercises/05-st-the-jump-back/JumpBack.lean`, and the answers are in `ANSWERS.toml` in the same folder.

### 08-05 check your explanation
**A good answer, for 08-05-ex2 (at most one left over):**

- *What I proved, and why the statement says what I meant:* "For every list, the length is at most twice the number of pairs plus one: at most one element is left over. With `pairs_le` it pins `pairs xs` to half the length, rounded down. The statement uses the chapter's own `length` and `pairs`, so it is about those definitions."
- *Which hypothesis or definition, if changed, breaks it:* "If `pairs` took three elements at a time, two could be left over and the claim would fail for a list of length 2. If the middle equation `[_] => 0` were dropped, the definition would not cover every list."
- *What this proof does not establish:* "Which elements end up paired, or that `pairs` runs in linear time. It rests on `omega`, the rewrites and the axioms they use."

**A good answer, for 08-05-ex2m (stamps of four and five):**

- *What I proved:* "Every amount from 12 on is a sum of 4s and 5s. The step takes one 4 off, so the four amounts 12 to 15 are done by hand."
- *What breaks it:* "The hypothesis `12 ≤ n`: 11 cannot be paid with 4s and 5s, so the claim is false without it. With only three amounts by hand, 15 reaches the step and asks about 11, which is outside the claim."
- *What it does not establish:* "The fewest stamps, or how to find a payment quickly. It says nothing below 12."

**A weak answer:** "It proves it by fun_induction" or "by strong induction".

**Why it is weak:** it names the tactic, not the claim; it does not say why the step needed that induction (the recursion jumps back two, or four), and it says nothing about what the proof leaves out.

## 08-06 · Inductive predicates: rules that build proofs

### 08-06-ex1 hint 1
`ev_ten`: build a proof that 10 is even using only the two rules. `not_ev_three`: you are given a proof `h` that 3 is even by the rules; show that no such proof can exist, by finding that every way it could have been built is impossible.

### 08-06-ex1 hint 2
Building: the only rule whose conclusion can be `Ev` of a number above 1 is `add_two`, and `apply Ev.add_two` leaves its premise, the number two smaller, as the new goal. Using: `cases h` keeps one goal per rule that can conclude `Ev 3`. One `cases` is not enough: the kept rule hands you a proof about a smaller number, and Lean prints that number as a sum. Here is the leftover state of `demos/EvOneCaseLeft.lean`, which stops after one `cases`:

```text
h✝ : Ev (0 + 1)
```

`0 + 1` is the number 1. No rule concludes `Ev 1`.

### 08-06-ex1 hint 3
`ev_ten` is four more `apply Ev.add_two` lines and `exact Ev.zero`. `not_ev_three` is `cases h with`, then `| add_two m hm => cases hm`.

### 08-06-ex1 hint 4
The full solution is `solutions/chapters/08-induction/exercises/06-ex1-build-and-refute/EvBuild.lean`.

### 08-06-ex2 hint 1
`sorted_tail_tail`: in a sorted list, drop the first two elements, and what is left is still sorted. `sorted_head_le`: in a sorted list with at least two elements, the first is at most the second.

### 08-06-ex2 hint 2
Both start with `cases h with`. A list of the form `x :: y :: rest` can only be concluded by the rule `cons`: `nil` concludes `[]`, `single` concludes a list of one element. So write one alternative, `| cons _ _ _ hxy h' =>`, and read what you hold: `hxy : x ≤ y` and `h' : Sorted (y :: rest)`. `sorted_head_le` needs one of them. `sorted_tail_tail` needs the proof about `rest`, which sits one rule further in: take `h'` apart the same way, or hand it to `sorted_tail`.

### 08-06-ex2 hint 3
`sorted_head_le` is `cases h with` and `| cons _ _ _ hxy h' => exact hxy`. `sorted_tail_tail` can be one line, `exact sorted_tail y rest (sorted_tail x (y :: rest) h)`, or a second `cases h' with` inside the `cons` case, with a `single` case and a `cons` case.

### 08-06-ex2 hint 4
The full solution is `solutions/chapters/08-induction/exercises/06-ex2-sorted-tails/SortedTail.lean`.

### 08-06-ex2m hint 1
If `m` is even by the rules and `n` is even by the rules, then `m + n` is even by the rules.

### 08-06-ex2m hint 2
Rule induction, as in `ev_double`: `induction` on one of the two proofs, one case per rule. Which one? `+` takes apart the number on its right (lesson 07-01), so induct on the proof about `n`, `hn`. In the `zero` case `n` has become `0`, and `m + 0` computes to `m`. In the `add_two` case `n` has become `k + 2`, and `ih` is the claim for `k`.

### 08-06-ex2m hint 3
The first line is `induction hn with`. The `zero` case is `exact hm`. In the `add_two k hk ih` case, `apply Ev.add_two` leaves exactly the claim `ih` proves.

### 08-06-ex2m hint 4
The full solution is `solutions/chapters/08-induction/exercises/06-ex2m-even-plus-even/EvAdd.lean`.

### 08-06-st hint 1
Each supplied proof starts by asking which rule built `h`. The questions ask how many rules survive that question for three different numbers inside `Ev`, and what the survivor hands you.

### 08-06-st hint 2
A rule survives when its conclusion can equal the number inside `Ev`: `zero` concludes `Ev 0`, `add_two` concludes `Ev (m + 2)` for its own `m`. Each survivor is one goal. For `ev_minus_four`, one `cases` turns a proof about `n + 4` into a proof about a number two smaller; that is still not `Ev n`.

### 08-06-st hint 3
Read the states with `./prove goals` on the file, or with the cursor at the end of each `cases h` line. For the proof: `cases h with`, then `| add_two m hm =>`, then `cases hm with` and `| add_two k hk => exact hk`.

### 08-06-st hint 4
The full solution is `solutions/chapters/08-induction/exercises/06-st-cases-on-a-rule/RuleCases.lean`, with `ANSWERS.toml` beside it. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 08-06 check your explanation
**A good answer, for 08-06-ex2 (sorted tails):**

- *What I proved, and why the statement says what I meant:* "If a list `x :: y :: rest` is sorted by the three rules of `Sorted`, then `x ≤ y`, and `rest` is sorted. Only the rule `cons` can build a proof about a list with two known elements in front, and its premises are exactly these facts, so the theorems say what the rules mean."
- *Which hypothesis or definition, if changed, breaks it:* "The hypothesis `h`: without it `[2, 1]` breaks `sorted_head_le`. If the `cons` rule did not demand `x ≤ y`, `sorted_head_le` would be false, since the rules would then build a proof of `Sorted [2, 1]`."
- *What this proof does not establish:* "Anything about a sorting function, or that `Sorted` matches what a reader means by sorted; that is a question about the rules. It is about lists of `Nat` only."

**A good answer, for 08-06-ex2m (even plus even):**

- *What I proved:* "If `m` and `n` each have a derivation by the rules of `Ev`, so does `m + n`, by induction on the derivation of `Ev n`: one case per rule, with the induction hypothesis for the premise of `add_two`."
- *Which choice made it short, and what breaks it:* "Inducting on `hn` is shorter, because `m + 0` computes to `m` and `m + (k + 2)` to `(m + k) + 2`. Inducting on `hm` also works, with an extra rewrite: the base case asks for `Ev (0 + n)`, which `rw [Nat.zero_add]` turns into `Ev n`, and the step needs `m + 2 + n` regrouped as `(m + n) + 2`. What really breaks it is the definition: dropping the premise `h : Ev n` from `add_two` would make every number from 2 on even, and the theorem would say much less."
- *What it does not establish:* "That `Ev` means 'divisible by 2' or agrees with `isEven`; each link is a separate theorem, and `ev_double` gives only one direction."

**A weak answer:** "I used cases and induction on the hypothesis, and it worked."

**Why it is weak:** it names tactics, not claims. It does not say which rules could build the proof, what each case received, or what the result leaves unconnected to `isEven` or to division.

## 08-mx · Mixed

### 08-mx hint 1
Three claims about natural numbers. `zero_or_succ`: every `n` is `0`, or it is `m + 1` for some `m`. `double_ne_one`: `double n` never equals 1. `le_double`: `n` is at most `double n`. Before you write a line, ask of each claim: to prove it for `k + 1`, do I need to know it already for `k`?

### 08-mx hint 2
One tool per claim.

- `zero_or_succ`: a case split on `n`, `cases n` (lesson 08-01 shows the two shapes, `0` and `k + 1`). No hypothesis about `k` is needed. In each case choose a side with `left` or `right` (05-02), and in the second case give the witness `k` (06).
- `double_ne_one`: a case split on `n` again. For `0`, the claim is about one closed number, which `decide` settles. For `k + 1`, open `double` once with `rw [double]` (08-01); the goal is then about `double k + 2`, and that is never 1 whatever `double k` is, so `omega` finishes with `double k` as an opaque atom.
- `le_double`: induction on `n` (08-01). After `rw [double]` the step's goal is about `double k + 2`, and `omega` needs a fact about the atom `double k` to close it: the induction hypothesis `k ≤ double k`. `omega` alone, without the hypothesis, cannot.

### 08-mx hint 3
First lines: `zero_or_succ` and `double_ne_one` start with `cases n with`, and `le_double` with `induction n with`. In `zero_or_succ`, the case `| succ k =>` is `right`, then `exact ⟨k, by rfl⟩`. In the other two, the case for `k + 1` starts with `rw [double]`.

### 08-mx hint 4
The reference solution is `solutions/chapters/08-induction/exercises/mx-pick-the-tool/PickTheTool.lean`, and why each claim needs the tool it does is in `EXPLAIN.md` next to it. Compare your three choices from hint 1 with it before you read the proofs.

## 08-review · Review

### 08-review hint 1
The theorem says that the flattened log holds as many events as the batches together. The pull request says the one leftover goal "holds because the loop starts empty". Run the check and read the leftover goal next to the hypotheses: is it true for every buffer the step can meet?

### 08-review hint 2
The unsolved goal is `append buf b = []`, in the step of the helper `key`, which is proved by induction on the batches. It comes from `rw [ih (append buf b)]`: `ih` carries the premise `buf = []`, so using it at the buffer `append buf b` asks for a proof that this buffer is empty. Read `ih` next to the goal (lesson 08-04: a hypothesis covers only the values the statement leaves general). With `h0 : buf = []`, the leftover goal says `b = []`, which is false for any batch with an event.

### 08-review hint 3
The premise `buf = []` in `key` is the flaw. Remove it from `key`, the name `h0` from each `intro`, the argument `(append buf b)` from `ih`, and `(by rfl)` from `key []`. The step then becomes `rw [flushLoop, ih, countAll, length_append]` and `omega`.

### 08-review hint 4
The fixed proof is `solutions/chapters/08-induction/review/BatchLog.lean`, and a model review comment is `solutions/chapters/08-induction/review/REVIEW-ANSWER.md`. Write your own comment before you open the second one.

## 08-ai1 · AI item

### 08-ai1 hint 1
The assistant says it proved the contract, and its theorems do build. Your job is to decide whether the theorem it proved is the contract: the same statement, for the same numbers. A proof of a different statement can be perfectly correct and still not be what you asked for.

### 08-ai1 hint 2
Compare the two headers named `attempts_length`, one in `RetryCount.lean` and one in `output/Proof.lean.txt`, hypothesis by hypothesis. Then paste the assistant's theorems over the region, as step 3 of the README says, and read the statement-lock line of the report. For your notes: `decide` settles closed claims by computing them, and a bound such as `n < 100` turns a claim about every `n` into a finite list of closed claims (lesson 08-01, `demos/DecideNeedsClosed.lean`).

### 08-ai1 hint 3
The fix is the contract theorem, its header exactly as shipped, proved by `induction n with`. The base case `| zero =>` is a computation: the log `attempts 0` has one entry, and `2 * 0 + 1` is 1. In the step `| succ k ih =>`, open `attempts` once and `length` twice, so the goal mentions `length (attempts k)`, which `ih` is about: `rw [attempts, length, length, ih]`, then linear arithmetic.

### 08-ai1 hint 4
The solved file is `solutions/chapters/08-induction/ai/1-decide-not-induction/RetryCount.lean`, and the verdict with its evidence is `solutions/chapters/08-induction/ai/1-decide-not-induction/ANSWER.md`. Write your own verdict in `NOTES.md` before you open the answer.

## 08-gate · Gate 08 and its twin

### 08-gate hint 1
Three proofs. `totalAcc_eq`: the fast total, started from any running sum `acc`, is the plain total plus `acc`. `totalFast_eq`: the fast total started at zero is the plain total. `stock_restock`: after a restock round, the stock is the old stock plus one unit for each bin. Prove them in that order; the second one is a consequence of the first. If `omega` fails in the step of `totalAcc_eq` and lists a letter for a term `totalAcc rest (…)`, your proof has met the stuck step of lesson 08-04: compare it with `demos/LoopStuck.lean` there.

### 08-gate hint 2
- `totalAcc_eq`: induction on the list `xs`, with one case for `[]` and one for `x :: rest`. In the step, `totalAcc (x :: rest) acc` opens to `totalAcc rest (acc + x)`: the running sum has changed. The induction hypothesis must therefore hold for every running sum, not for the one `acc` you started with, so keep `acc` general (lesson 08-04): `generalizing acc`, or `revert acc` before the induction.
- `totalFast_eq`: no induction. Open `totalFast`, then use `totalAcc_eq` at the running sum zero; linear arithmetic finishes it.
- `stock_restock`: induction on the shelf `s`. A bin has two smaller shelves, so the step gets two hypotheses, one for each (lesson 08-02 on the Essentials path; 08-03 in full). Open `restock`, `stock` and `bins` with `rw`, use both hypotheses, and finish with `omega`.

### 08-gate hint 3
First lines: `totalAcc_eq` starts `induction xs generalizing acc with`, and its step is `| cons x rest ih =>`. `totalFast_eq` starts `rw [totalFast, totalAcc_eq]`. `stock_restock` starts `induction s with`, and its step is `| bin c l r ihl ihr =>`: the names after `bin` are its three fields, then one hypothesis per subshelf.

### 08-gate hint 4
The reference solution is `solutions/chapters/08-induction/gate/Ledger.lean`. Before you open it, run `./prove check --gate 08` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 08-gate paper rubric
**A complete answer contains these five parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. The base case: for the empty list, `totalAcc [] acc` is `acc` by the first equation of `totalAcc`, and `total []` is 0 by the first equation of `total`, so both sides are `acc`. [08-02]
2. The induction hypothesis is stated in full and says "for every starting sum": for every `a`, `totalAcc rest a = total rest + a`. A hypothesis "for this `acc`" is the weak one. [08-04]
3. The step: `totalAcc (x :: rest) acc` is `totalAcc rest (acc + x)` by the second equation, so the hypothesis is used at the running sum `acc + x`, not at `acc`, and that choice is named and justified. [08-04]
4. The arithmetic: the step needs `total rest + (acc + x) = (x + total rest) + acc`, a rearrangement of a sum, true by associativity and commutativity of `+` (what `omega` checks). [08-02]
5. Section 2: with `acc` fixed before the induction, the hypothesis speaks only about that `acc`, while the step needs it at `acc + x`; the two differ, so the proof is stuck even though the statement is true. Keeping `acc` general makes the hypothesis a statement about every running sum, which includes `acc + x`. Section 3: in a direct induction on `totalFast_eq`, the step meets `totalAcc rest (0 + x)`, a running sum that is not zero in general, and the hypothesis is only about zero; the general statement is stronger, and so is its hypothesis. [08-04]

**A weak answer:** "Base case: both are zero. Step: use the induction hypothesis, then omega. You need generalizing because otherwise Lean complains. totalFast is a special case."

**Why it is weak:** the base case is about `acc`, not zero; "use the induction hypothesis" does not say at which running sum, which is the whole point of the proof; "Lean complains" names no reason (the hypothesis is about the wrong running sum); and "special case" does not say why the special case cannot be proved on its own.

### 08-gate-twin hint 1
Three proofs. `timesAcc_eq`: the loop, started from any accumulator `acc`, gives the plain sum `times b n` plus `acc`. `timesAcc_zero`: the loop started at 0 gives `times b n`. `leaves_graft`: grafting doubles the number of leaves. Prove them in that order; the second one is a consequence of the first.

### 08-gate-twin hint 2
- `timesAcc_eq`: induction on the number of steps `n`. In the step, `timesAcc b (k + 1) acc` opens to `timesAcc b k (acc + b)`: the accumulator has changed, so keep `acc` general (lesson 08-04). Once `times` is opened and the hypothesis is used, what is left is linear arithmetic, which `omega` closes.
- `timesAcc_zero`: no induction. Use `timesAcc_eq`, then linear arithmetic.
- `leaves_graft`: induction on the tree `t`, with two hypotheses in the node case, one for each subtree (lesson 08-02 on the Essentials path; 08-03 in full). The leaf case is a computation once `graft` and `leaves` are opened.

### 08-gate-twin hint 3
First lines: `timesAcc_eq` starts `induction n generalizing acc with`, and its step is `| succ k ih =>` with `rw [timesAcc, ih, times]` and `omega`. `timesAcc_zero` starts `rw [timesAcc_eq]`. `leaves_graft` starts `induction t with`, and its node case is `| node v l r ihl ihr =>`.

### 08-gate-twin hint 4
The reference solution is `solutions/chapters/08-induction/gate/twin/MulLoop.lean`. Before you open it, run `./prove check --gate 08 --twin` and read which theorem and which check the report names.

### 08-gate-twin paper rubric
**A complete answer contains these five parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. The base case: for `n = 0`, `timesAcc b 0 acc` is `acc` by the first equation of `timesAcc`, and `times b 0` is 0, so the right side is `0 + acc`, which is `acc`. [08-01]
2. The induction hypothesis is stated in full and says "for every starting value": for every `a`, `timesAcc b k a = times b k + a`. A hypothesis "for this `acc`" is the weak one. [08-04]
3. The step: `timesAcc b (k + 1) acc` is `timesAcc b k (acc + b)` by the second equation, so the hypothesis is used at the starting value `acc + b`, and that choice is named and justified. [08-04]
4. The arithmetic: the step needs `times b k + (acc + b) = (times b k + b) + acc`, a rearrangement of a sum, true by associativity and commutativity of `+` (what `omega` checks). [08-02]
5. Section 2: with `acc` fixed before the induction, the hypothesis speaks only about that `acc`, while the step needs it at `acc + b`. Section 3: in a direct induction on `timesAcc_zero`, the step meets `timesAcc b k (0 + b)`, a starting value that is not 0 in general, and the hypothesis is only about 0; the general statement gives the stronger hypothesis. [08-04]

**A weak answer:** "Base case: 0 = 0. Step: apply the hypothesis and rearrange. acc must be general or the proof breaks. timesAcc_zero is easier."

**Why it is weak:** the base case is about `acc`, not 0; "apply the hypothesis" does not say at which starting value; "rearrange" hides which facts about `+` are used; "the proof breaks" names no reason; and `timesAcc_zero` is not easier on its own, which is the point of section 3.
