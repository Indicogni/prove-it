---
id: capstone-stack-vm-refine
tier: capstone
minutes: 120
lesson: 26-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Part `refine`: the production machine, proved

Part `vm` proved the compiler correct on `exec`, the list machine. Production does not run `exec`. It runs `run`: the same instructions in an array, the stack in an array that grows at its end, and one `for` loop over the code (lessons 20-01 and 20-03). Part `diff` shows the code. A proof about `exec` says nothing about `run` until someone proves that the two machines agree. That proof is a **refinement**, the statement of chapter 25: the fast machine does what the simple one does, through an **abstraction function** that says which list stack each array stack stands for.

In this part you write that function, prove the commuting square for one instruction and then for a whole program, and collect the payoff: `run` gives the value of every rule on every request. Part `diff` then tests the next release, which nobody has proved yet.

File: `capstones/stack-vm/refine/RefineVM.lean`

## Step 1: read the two machines side by side

1. Read the supplied code after the compiler. `runFrom env code start` is the loop of part `diff`'s `run`, started on the array stack `start`, and `run` starts it on the empty array. `stepA env i a` is **one pass** of that loop, written as a function: the new array stack, or `none` when the stack holds too few values. `execA` runs the passes one after the other over a list of instructions, the way `exec` runs `step`. `answer` is what the loop returns at the end: the one value left on the stack, or `none`.
2. **`runFrom_eq`** and **`run_eq`** are supplied with their proofs. They say that the loop and the recursion `execA` compute the same thing. This is lesson 20-05's move for a loop that can stop early: turn the loop over the array into a loop over its list (`Array.forIn_toList`), then induct on the list. Read the proof once; you do not change it.
3. Put the two machines side by side on one instruction. After `push 4200` and `push 5000` on an empty stack, the list machine holds `[5000, 4200]`: the top is the **first** element. The array machine holds `#[4200, 5000]`: the top is the **last** element. The two stacks hold the same values in opposite orders.

## Step 2: the abstraction function

4. **`abs a`** (region `s1`): the list stack that the array stack `a` stands for, top first. Lesson 25-01's abstraction function goes from the fast representation to the simple one, never the other way. It fits on one line: an array has `toList` (lesson 20-03), and a list can be turned around with `List.reverse`, as `compactOldest` does in lesson 25-03. The hidden checks run it on `#[]`, on `#[1, 2, 3]` and on an array built with `push`.

## Step 3: the square for one instruction

5. **`step_square`**: on every array stack `a`, one pass of the loop and one step of the list machine on `abs a` agree. Both sides are `Option`s, so "agree" means: both fail, or both succeed and the new array stands for the new list. That is the square of lesson 25-01, `abs (implOp s) = specOp (abs s)`, with `Option.map abs` on the fast side because a pass can fail.

   In `bin` and `select`, the list machine's `step` looks at the shape of the stack: fewer than two values, or two values and a rest. Split on the shape of `abs a` and keep the equation, with `rcases h : abs a with …` (lesson 21-01): each case then holds `h : abs a = …`, which is what tells you about the array.

   In each case, you need to know what `a.back?` and `a.pop` are, given what `abs a` is. That is a fact about arrays and lists, and finding it is part of this step (`search` is on for this part, as in lesson 11-03): state a helper in the `helpers` region, such as "if `abs a = x :: rest`, then `a.back? = some x` and `abs a.pop = rest`", and look for the library facts that prove it. The facts you need connect `Array.toList` with `push`, `pop` and `back?`, and `List.reverse` with `::`. `#check` each one before you use it, and `simp?` reports the ones `simp` used.
## Step 4: the square for a whole program

6. **`exec_square`**: the loop, run on any array stack, and the list machine, run on the list stack it stands for, agree on every program. Induction on `code`, with `a` generalized, because each pass changes the array stack (lesson 08-04, again). In the step, both `execA` and `exec` are a `match` on one pass, and `split` takes apart the one on the left (lesson 09-03). `step_square` at `a` tells you what the right side does in each case.

## Step 5: the payoff

7. **`compile_exec`** and **`compile_correct`**: part `vm`'s two compiler theorems, stated again because the parts do not import each other. Paste your proofs from part `vm`.
8. **`run_refines`**: on every program, `run` answers what `exec` leaves on the empty stack, when it leaves exactly one value (`single`). This is the refinement in one line: start from `run_eq`, use `exec_square` on the empty array, and finish with a helper that says what `answer` returns, given what `abs` returns. State that helper for any `o : Option (Array Int)`, so `cases o` gives you the two cases, or split on the expression with `cases h :`.
9. **`run_correct`**: the production machine gives every rule's value. Two rewrites and one computation.

## Step 6: what the square rejects

10. **`swapped_breaks_square`**: `stepSwapped` is the pass with bug 1 of part `diff`, operands in the wrong order. The square is false for it. Prove it as in lesson 12-04: assume the square, apply it to one instruction and one array stack where the swap shows, and let `decide` evaluate both sides. Compare with part `diff`: there, a generator has to produce a rule that shows this bug. Here, one instruction on one stack does, because the square is checked one pass at a time.

## What the grader checks

The statement lock, the axioms, and the tactic policy of the software path at the capstone, with library facts allowed (`search`). Your `abs` must have the type `Array Int → Stack` and use only the vocabulary of this part: `Array.toList`, `Array.size`, folds over arrays and lists, `List.reverse`, appends, `match` and constructors. The hidden checks run `abs` on three arrays, run `run` on a compiled rule, apply `run_correct` at a rule the file does not use, apply `run_refines` to code that runs out of values and to code that leaves two values, and apply `exec_square` from an array stack that already holds a value.

Not checked here: anything about `runV2`, the release candidate. It keeps its stack in `Int64`, so its square would need facts about 64-bit arithmetic, and the square fails once a value goes beyond 64 bits. Part `diff` finds a rule where that happens.

Done when: `./prove check capstones/stack-vm/refine` prints "goal met: pass" for `RefineVM.lean`.
