---
id: capstone-stack-vm-vm
tier: capstone
minutes: 120
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part `vm`: the compiler and the optimizer, proved

A compiler bug is the worst kind of bug in a rule engine: every rule that goes through the broken path is wrong, on every request, and a test of one rule shows nothing about the next. This part proves the compiler and the optimizer right for every rule, every request and every stack.

Read the supplied code of `StackVM.lean` first, top to bottom, with the README's table "If you have never met a stack machine" beside you. Then try three small runs by hand, in a scratch copy of the file or in the playground: what does `compile` produce for `Expr.bin Op.sub (Expr.var "cart_total") (Expr.lit 300)`, and what does `exec` leave, on the request `[("cart_total", 4200)]`, on a stack that already holds `[7]`? Then run it on the empty request `[]`, where the field reads as 0. (Use `#eval` in the scratch copy, never in the graded file.) Notice where the left operand's value sits when `bin sub` runs: below the right operand's value. `step` takes the top value as `b` and the one below it as `a`, and computes `a - b`.

File: `capstones/stack-vm/vm/StackVM.lean`

Do not open `impl/agent-handoff/` or `templates/CONTRACT.lean` before this part and part `fold` pass. The agent's reply holds its own proofs of this part's theorems, and the template supplies `fold`'s `isFolded`; opening either earlier marks the parts "passed with help" (`HINTS.md`).

## Part 1: the compiler

1. **Try the short statement first.** Before you touch `compile_exec`, try to prove `compile_correct` directly, by `induction e`. Write it in a scratch copy of the file, not in the graded one. The `lit` and `var` cases close. Then look at the goal of the `bin` case in the Infoview, and at the two induction hypotheses. Each hypothesis talks about the code of one operand **run alone** and **on the stack `stk`**. In the goal, the code of the left operand runs with more code after it (the right operand's code and a `bin`), and the code of the right operand runs on a stack that already holds the left operand's value. Neither hypothesis fits. Write down, in a sentence, what a hypothesis would have to say to fit. This is lesson 08-04's situation, in a compiler.
2. **`compile_exec`.** The statement that fits: the code of `e`, followed by **any** further code `rest`, run on **any** stack `stk`, does what `rest` does on `stk` with the value of `e` pushed. Prove it by induction on `e`, with `rest` and `stk` generalized (lesson 08-04), so that each induction hypothesis holds for every `rest` and every `stk`, and you can choose them in the step. In the `bin` case:
   - unfold `compile` and regroup the appends to the right with `List.append_assoc`, so that the goal starts with the code of `a`, followed by everything else;
   - use the hypothesis for `a`, with "everything else" as its `rest`;
   - use the hypothesis for `b`, on the stack that now holds the value of `a`;
   - what is left is one `bin` step followed by `rest`, which computes: `rfl` closes it.

   The first three moves are rewrites. `simp only` can make several rewrites in one step, and it chooses `rest` and `stk` for each hypothesis by matching, so you need not write them out. The `cond` case is the same with four hypotheses.
3. **`compile_correct`.** The special case with no further code: `rest = []`. Take `compile_exec` with `[]`, remove the `++ []` with the library fact `BRIEF.md` lists for it, and the machine on the empty code list is one step of computation.

## Part 2: the optimizer

4. **`optimize_sound`.** Induction on `e`, with nothing generalized: here the statement is already strong enough, because `eval` of a node is built from `eval` of its children with the same request. The `bin` and `cond` cases each start with a `match` on the optimized children. Unfold `optimize` with `simp only [optimize]` and take the `match` apart with `split` (lesson 09-03). In the branch where both children folded to constants, name the two constants and the two equations that say so, as lesson 09-03 does after a `split`. Then the goal mentions `eval env a`, and the equations talk about `optimize a`: use an induction hypothesis in the direction that brings `eval env (optimize a)` into the goal, so that the equation applies. In the `cond` case the constant branch has an `if`, and `split` takes it apart too.
5. **`pipeline_correct`.** The two halves, one after the other: two rewrites.

## Part 3: what the compiler statement rejects

6. **`swapped_killed`** and **`leaky_killed`.** A statement of the form `¬ ∀ env e stk, P env e stk` is proved by assuming the `∀` (`intro h`), applying it to one request, one rule and one stack where `P` fails, and deriving `False`. Both sides are closed computations once the values are chosen, so `decide` (lesson 01-05) can settle the false equation. For `compileSwapped`, which rule shows the swap? It changes only the code of an operation, `bin`, so the rule needs one, and the swap shows only when the order of the operands matters: not an addition, and not a multiplication. For `compileLeaky`, any rule will do.
7. Run `./prove check capstones/stack-vm/vm`. It grades this file alone with every check of the capstone's grader.

## Then write it up

Fill in the `vm` blocks of `templates/STATEMENTS.md`. In `DECISIONS.md`, say why `compile_correct` names the whole stack `stk` and not only its top, and which of the two kills shows it.

Done when: `./prove check capstones/stack-vm/vm` prints "goal met: pass" for `StackVM.lean`.
