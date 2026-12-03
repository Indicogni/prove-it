<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: the stack-VM capstone

Four hints for each part. Open one at a time, and try again after each.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the move or the check the part turns on.
- **Hint 3** gives the first lines, the key value or the command whose output is the evidence.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 means the part is "passed with help". `./prove hint capstone-stack-vm-<part> <level>` prints one hint and records the highest level you opened for that part, which `./prove progress` then shows. Reading this file directly is recorded by nothing: if you do, write one line in your `MEMO.md` naming the hints you read. It is an honour system, as in every part of the course.

Two shipped files also count as help when you open them early. `templates/CONTRACT.lean` supplies an `isFolded`, which is part `fold`'s region `s1`, and `impl/agent-handoff/RuleVM.lean` holds proofs of part `vm`'s theorems. Opening either before `vm` and `fold` pass marks those parts "passed with help", as reading `solutions/` does.

### capstone-stack-vm-vm hint 1
Prove that the compiled code of any rule, run on any stack, leaves exactly the rule's value on top of that stack; that the optimizer never changes a rule's value; that the two together compute the rule as written; and that two wrong compilers fail the compiler statement. Start with `compile_exec`: `compile_correct` and the pipeline follow from it.

### capstone-stack-vm-vm hint 2
`compile_correct` cannot be proved by induction on `e` alone: in the step for `bin op a b`, the code of `a` runs with more code after it, and the code of `b` runs on a stack that holds the value of `a`, and its induction hypotheses cover neither. `compile_exec` says what happens with any code after and on any stack, and its induction must generalize both (lesson 08-04). Regroup the appends with `List.append_assoc` so the code of `a` comes first. In `optimize_sound`, `split` takes apart the `match` on the optimized children (lesson 09-03).

### capstone-stack-vm-vm hint 3
`compile_exec` starts `induction e generalizing rest stk with`; the `bin` case is `simp only [compile, List.append_assoc, iha, ihb]` then `rfl`. `compile_correct` starts `have h := compile_exec env e [] stk`. In `optimize_sound`, the constant branch of the `bin` case is `next x y hx hy =>` then `simp only [eval, ← iha, ← ihb, hx, hy]`. The kills use `Expr.bin Op.sub (Expr.lit 5) (Expr.lit 3)` and `Expr.lit 7`, each on the empty request and the empty stack, closed by `decide`.

### capstone-stack-vm-vm hint 4
The reference is `solutions/capstones/stack-vm/vm/StackVM.lean`. Reading it before you pass marks the part "passed with help".

### capstone-stack-vm-fold hint 1
Write a check that says a rule has nothing left to fold, then one statement about any optimizer that is false for every optimizer that gets a value wrong, does too little, or makes a rule bigger, and prove it for `optimize`.

### capstone-stack-vm-fold hint 2
A good `spec` has one clause per way an optimizer can fail: it changes the value of a rule; it leaves something foldable; it makes the rule bigger. Each clause is a decidable statement about `opt p.2`, the optimized rule, and `p.2`, the rule as written, on the request `p.1`. If the grader names a wrong optimizer that your statement accepts, read its one-line description and ask which of the three it is. The proof of each clause is an induction on the rule with the case structure of `optimize`: `simp only [optimize]`, then `split`.

### capstone-stack-vm-fold hint 3
The statement is `∀ p : Env × Expr, eval p.1 (opt p.2) = eval p.1 p.2 ∧ …`, with two more clauses joined by `∧`, one with `isFolded` and one with `size`. `isFolded` has six rows, two of them `false`. In the proof of the folded clause, the branch where the children did not both fold starts `next a' b' hlit =>` then `cases a' <;> cases b' <;> simp_all [isFolded]`. The size clause ends each case with `simp only [size]` and `omega`.

### capstone-stack-vm-fold hint 4
The reference is `solutions/capstones/stack-vm/fold/FoldSpec.lean`, and the wrong optimizers your statement is graded against are in `solutions/capstones/stack-vm/fold/mutants/`. Reading either before you pass marks the part "passed with help".

### capstone-stack-vm-refine hint 1
Write the function that turns the production machine's array stack into the list machine's stack, prove that one pass of the loop and one step of the list machine agree through it, then that a whole program does, and conclude that `run` gives every rule's value. Then show that a pass with the operand-order bug breaks the square.

### capstone-stack-vm-refine hint 2
The array's top is its last element and the list's top is its first, so `abs` turns the array's list around. In `step_square`, `push` and `load` need one fact, what `abs` does after `push`; `bin` and `select` need a helper that says what `back?` and `pop` give when `abs a` starts with a value, and one for when `abs a` is empty. Split on `abs a` with `rcases h : abs a with …` (lesson 21-01) and use the helpers with `h`. `exec_square` is the same induction as `compile_exec`: generalize the stack. `run_refines` needs one more helper: what `answer a` is, given what `abs a` is.

### capstone-stack-vm-refine hint 3
`abs a` is `a.toList.reverse`. The library facts behind the helpers are `Array.toList_push`, `Array.toList_pop`, `Array.getLast?_toList`, `List.reverse_eq_cons_iff` and `List.reverse_eq_nil_iff`; `#check` each. The `bin` case starts `rcases h : abs a with _ | ⟨b, _ | ⟨x, rest⟩⟩`, and its last case uses the "starts with a value" helper twice, once for `a` and once for `a.pop`. `exec_square`'s step is `have hsq := step_square env i a`, `simp only [execA, exec]`, then `split`, and `rw [h] at hsq` in each case. The kill uses `Instr.bin Op.sub` on `#[5, 3]` and the empty request, closed by `decide`.

### capstone-stack-vm-refine hint 4
The reference is `solutions/capstones/stack-vm/refine/RefineVM.lean`. Reading it before you pass marks the part "passed with help".

### capstone-stack-vm-diff hint 1
Write a generator of test cases that makes the differential test fail on every buggy machine and pass on the production one, find a case where the release candidate disagrees with `eval`, shrink it to at most three nodes, and prove both facts about it.

### capstone-stack-vm-diff hint 2
Each bug shows only on some cases: a bug in `≤` needs two equal compared values; a bug in reading a missing field needs a rule that reads one; the release candidate's bug needs numbers that do not fit in 64 bits. Your generator has to make each kind often enough that 300 cases contain one. Choose with `pick`, not `%`, and give each child of a node its own seed. To shrink, remove one part at a time and keep the change while `agrees runV2` still fails.

### capstone-stack-vm-diff hint 3
`genExpr` is a `match d with`: at `0`, a leaf; at `d' + 1`, `match pick s 5 with` and a node per answer, the children made with `genExpr (nextSeed s) d'` and the next seeds. Constants: mix 0, 1, 2, `pick t 1000`, its negative, and `t * t`. Fields: three names that `genCase` puts in the request and a fourth it never does. The smallest case for `runV2` has one node: a constant.

### capstone-stack-vm-diff hint 4
The reference is `solutions/capstones/stack-vm/diff/DiffTest.lean`. Reading it before you pass marks the part "passed with help".

### capstone-stack-vm-handoff hint 1
Decide whether to merge the agent's reply, name the command whose output decides it, name the flaw with one taxonomy tag and the definition the reply changed, then prove that the agent's optimizer is right about values and wrong about size.

### capstone-stack-vm-handoff hint 2
`./prove check` and `./prove axioms` judge the file on its own, so they can only find what is wrong inside it. `./prove ai-check --against` compares it with your contract: statements, and every definition the contract supplies that a statement uses. Read the message's explanation of its one decision, then ask who decides what `size` means: the contract, or the implementer.

### capstone-stack-vm-handoff hint 3
The deciding line is a `definition-bodies` line in the output of `./prove ai-check capstones/stack-vm/impl/agent-handoff/RuleVM.lean --against <your CONTRACT.lean>`. In `agent_sound`, the new case is `next h =>` then `obtain ⟨hop, hb⟩ := h`, `subst hop`, a `simp only` with the hypotheses and `hb`, and `omega`. For `agent_grows`, a rule of the form `(a + b) * 2`, with two fields for `a` and `b`.

### capstone-stack-vm-handoff hint 4
The protected answers are `solutions/capstones/stack-vm/handoff/VERDICTS.toml` and `ANSWERS.toml`, and the proofs are in `solutions/capstones/stack-vm/handoff/AgentSize.lean`. Reading them before you pass marks the part "passed with help".

### capstone-stack-vm-stretch hint 1
Prove the compiler correct for the language with `let`, where the machine's state is the fields and the stack.

### capstone-stack-vm-stretch hint 2
The body of a `let` runs with one more pair in front of the fields, so the induction hypothesis for it must hold for any fields: generalize `env` as well as `rest` and `stk`.

### capstone-stack-vm-stretch hint 3
The `letIn` case: `simp only [compile, List.append_assoc, iha]`, then `show` the goal with the code of `b` in front and `(x, eval env a) :: env` as the fields, then `rw [ihb]` and `rfl`.

### capstone-stack-vm-stretch hint 4
The reference is `solutions/capstones/stack-vm/stretch/LetBindings.lean`.
